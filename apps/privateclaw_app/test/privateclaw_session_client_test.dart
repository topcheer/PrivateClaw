import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:privateclaw_app/models/privateclaw_identity.dart';
import 'package:privateclaw_app/models/privateclaw_invite.dart';
import 'package:privateclaw_app/services/privateclaw_crypto.dart';
import 'package:privateclaw_app/services/privateclaw_session_client.dart';

const String _sessionKey = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const Duration _shortDeadline = Duration(milliseconds: 300);

/// Long enough for the 1 s first reconnect delay to fire when it must not.
const Duration _noReconnectWindow = Duration(milliseconds: 1400);

/// A loopback relay that upgrades every connection and hands the socket to
/// [onConnection]; the relay only ever sees the app side of the protocol.
class _FakeRelay {
  _FakeRelay._(this._server);

  final HttpServer _server;
  final List<WebSocket> sockets = <WebSocket>[];
  StreamSubscription<HttpRequest>? _subscription;
  int connectionCount = 0;

  static Future<_FakeRelay> start(
    Future<void> Function(WebSocket socket, int index) onConnection,
  ) async {
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final _FakeRelay relay = _FakeRelay._(server);
    relay._subscription = server.listen((HttpRequest request) async {
      final WebSocket socket = await WebSocketTransformer.upgrade(request);
      relay.sockets.add(socket);
      relay.connectionCount += 1;
      await onConnection(socket, relay.connectionCount);
    });
    return relay;
  }

  int get port => _server.port;

  Future<void> close() async {
    await _subscription?.cancel();
    for (final WebSocket socket in sockets) {
      await socket.close();
    }
    await _server.close(force: true);
  }
}

String _appWsUrl(_FakeRelay relay, String sessionId) =>
    'ws://127.0.0.1:${relay.port}/ws/app?sessionId=$sessionId';

PrivateClawInvite _inviteFor(_FakeRelay relay, String sessionId) =>
    PrivateClawInvite(
      version: 1,
      sessionId: sessionId,
      sessionKey: _sessionKey,
      appWsUrl: _appWsUrl(relay, sessionId),
      expiresAt: DateTime.utc(2030, 1, 1),
    );

/// Sends the host's encrypted welcome the way the relay delivers it: as a
/// `relay:frame` envelope the app decrypts with the session key.
Future<void> _sendWelcome(WebSocket socket, String sessionId) async {
  final PrivateClawCrypto crypto = await PrivateClawCrypto.fromSession(
    sessionId: sessionId,
    sessionKey: _sessionKey,
  );
  final Map<String, dynamic> envelope = await crypto.encrypt(<String, Object?>{
    'kind': 'server_welcome',
    'message': 'Welcome to the room.',
    'sentAt': DateTime.now().toUtc().toIso8601String(),
  });
  socket.add(
    jsonEncode(<String, Object?>{'type': 'relay:frame', 'envelope': envelope}),
  );
}

Future<Map<String, dynamic>> _firstAppFrame(WebSocket socket) async {
  await for (final Object? raw in socket) {
    final Object? decoded = jsonDecode(raw.toString());
    if (decoded is Map<String, dynamic> &&
        decoded['type'] == 'app:frame' &&
        decoded['envelope'] is Map<String, dynamic>) {
      return decoded['envelope'] as Map<String, dynamic>;
    }
  }
  throw StateError('The app never sent a frame.');
}

class _Recording {
  _Recording(this.client) {
    subscription = client.events.listen(events.add);
  }

  final PrivateClawSessionClient client;
  final List<PrivateClawSessionEvent> events = <PrivateClawSessionEvent>[];
  late final StreamSubscription<PrivateClawSessionEvent> subscription;

  bool hasNotice(PrivateClawSessionNotice notice, {String? reasonCode}) =>
      events.any(
        (PrivateClawSessionEvent event) =>
            event.notice == notice &&
            (reasonCode == null || event.reasonCode == reasonCode),
      );

  bool hasStatus(PrivateClawSessionStatus status) => events.any(
    (PrivateClawSessionEvent event) => event.connectionStatus == status,
  );

  bool hasWelcome() => hasNotice(PrivateClawSessionNotice.welcome);

  Future<void> dispose() async {
    await subscription.cancel();
    await client.dispose(notifyRemote: false);
  }
}

void main() {
  late _FakeRelay relay;

  setUp(() async {
    relay = await _FakeRelay.start((WebSocket socket, int index) async {});
  });

  tearDown(() async {
    await relay.close();
  });

  test('terminal relay errors stop reconnect attempts', () async {
    await relay.close();
    final _FakeRelay closingRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      socket.add(
        jsonEncode(<String, Object?>{
          'type': 'relay:error',
          'code': 'unknown_session',
          'message': 'PrivateClaw session not found. Generate a fresh QR code.',
          'sessionId': 'missing-session',
        }),
      );
      await socket.close(WebSocketStatus.policyViolation, 'unknown_session');
    });
    addTearDown(closingRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(closingRelay, 'missing-session'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await Future<void>.delayed(const Duration(milliseconds: 1300));

    expect(closingRelay.connectionCount, 1);
    expect(
      recording.hasNotice(
        PrivateClawSessionNotice.relayError,
        reasonCode: 'unknown_session',
      ),
      isTrue,
    );
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) =>
            event.notice == PrivateClawSessionNotice.relayError &&
            event.connectionStatus == PrivateClawSessionStatus.closed,
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isFalse);
  });

  test('a relay that accepts the socket but never attaches ends the join '
      'instead of spinning', () async {
    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(relay, 'silent-attach'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await Future<void>.delayed(_noReconnectWindow);

    expect(relay.connectionCount, 1);
    expect(
      recording.hasNotice(
        PrivateClawSessionNotice.connectionError,
        reasonCode: 'attach_timeout',
      ),
      isTrue,
    );
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) =>
            event.reasonCode == 'attach_timeout' &&
            event.connectionStatus == PrivateClawSessionStatus.error,
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isFalse);
    expect(recording.hasStatus(PrivateClawSessionStatus.closed), isFalse);
  });

  test('a host that never answers the handshake ends the join after the relay '
      'attached', () async {
    await relay.close();
    final _FakeRelay attachingRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      socket.add(
        jsonEncode(<String, Object?>{
          'type': 'relay:attached',
          'sessionId': 'silent-host',
          'expiresAt': '2030-01-01T00:00:00.000Z',
        }),
      );
    });
    addTearDown(attachingRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(attachingRelay, 'silent-host'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await Future<void>.delayed(_noReconnectWindow);

    expect(attachingRelay.connectionCount, 1);
    expect(recording.hasWelcome(), isFalse);
    expect(
      recording.hasNotice(
        PrivateClawSessionNotice.connectionError,
        reasonCode: 'handshake_timeout',
      ),
      isTrue,
    );
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) =>
            event.reasonCode == 'handshake_timeout' &&
            event.connectionStatus == PrivateClawSessionStatus.error,
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isFalse);
    // The invite stays usable: a host that was merely asleep must not make
    // the app forget the room.
    expect(recording.hasStatus(PrivateClawSessionStatus.closed), isFalse);
  });

  test('provider_not_ready on a first join ends it with the host offline '
      'reason and no reconnect loop', () async {
    await relay.close();
    final _FakeRelay offlineRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      socket.add(
        jsonEncode(<String, Object?>{
          'type': 'relay:error',
          'code': 'provider_not_ready',
          'message':
              'Provider connection is not registered with the relay yet.',
          'sessionId': 'host-offline',
        }),
      );
      await socket.close(WebSocketStatus.policyViolation, 'provider_not_ready');
    });
    addTearDown(offlineRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(offlineRelay, 'host-offline'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await Future<void>.delayed(_noReconnectWindow);

    expect(offlineRelay.connectionCount, 1);
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) =>
            event.notice == PrivateClawSessionNotice.relayError &&
            event.reasonCode == 'provider_not_ready' &&
            event.connectionStatus == PrivateClawSessionStatus.error,
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isFalse);
    expect(recording.hasStatus(PrivateClawSessionStatus.closed), isFalse);
  });

  test('provider_unavailable (host connection dropped) on a first join ends it '
      'the same way instead of reconnecting forever', () async {
    await relay.close();
    final _FakeRelay droppedRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      socket.add(
        jsonEncode(<String, Object?>{
          'type': 'relay:error',
          'code': 'provider_unavailable',
          'message':
              'PrivateClaw session host is currently offline. Ask the host to '
              'reopen the session.',
          'sessionId': 'host-dropped',
        }),
      );
      await socket.close(
        WebSocketStatus.policyViolation,
        'provider_unavailable',
      );
    });
    addTearDown(droppedRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(droppedRelay, 'host-dropped'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await Future<void>.delayed(_noReconnectWindow);

    expect(droppedRelay.connectionCount, 1);
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) =>
            event.notice == PrivateClawSessionNotice.relayError &&
            event.reasonCode == 'provider_unavailable' &&
            event.connectionStatus == PrivateClawSessionStatus.error,
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isFalse);
  });

  test('provider_not_ready after a live session keeps reconnecting instead of '
      'ending the session', () async {
    await relay.close();
    final Completer<void> welcomed = Completer<void>();
    final _FakeRelay flakyRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      if (index == 1) {
        socket.add(
          jsonEncode(<String, Object?>{
            'type': 'relay:attached',
            'sessionId': 'flaky-host',
            'expiresAt': '2030-01-01T00:00:00.000Z',
          }),
        );
        await _firstAppFrame(socket);
        await _sendWelcome(socket, 'flaky-host');
        welcomed.complete();
        await socket.close(WebSocketStatus.goingAway, 'host_restart');
        return;
      }
      socket.add(
        jsonEncode(<String, Object?>{
          'type': 'relay:error',
          'code': 'provider_not_ready',
          'message':
              'Provider connection is not registered with the relay yet.',
          'sessionId': 'flaky-host',
        }),
      );
      await socket.close(WebSocketStatus.policyViolation, 'provider_not_ready');
    });
    addTearDown(flakyRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(flakyRelay, 'flaky-host'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await welcomed.future;
    // 1 s first reconnect delay + 2 s after the first failed re-attach.
    await Future<void>.delayed(const Duration(milliseconds: 3600));

    expect(recording.hasWelcome(), isTrue);
    expect(
      recording.hasNotice(
        PrivateClawSessionNotice.relayError,
        reasonCode: 'provider_not_ready',
      ),
      isTrue,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isTrue);
    expect(flakyRelay.connectionCount, greaterThanOrEqualTo(3));
  });

  test('a silent socket while re-establishing a live session reconnects '
      'instead of ending the session', () async {
    await relay.close();
    final Completer<void> welcomed = Completer<void>();
    final _FakeRelay flakyRelay = await _FakeRelay.start((
      WebSocket socket,
      int index,
    ) async {
      if (index == 1) {
        socket.add(
          jsonEncode(<String, Object?>{
            'type': 'relay:attached',
            'sessionId': 'quiet-host',
            'expiresAt': '2030-01-01T00:00:00.000Z',
          }),
        );
        await _firstAppFrame(socket);
        await _sendWelcome(socket, 'quiet-host');
        welcomed.complete();
        await socket.close(WebSocketStatus.goingAway, 'host_restart');
      }
      // Later connections stay silent: the relay accepts but never attaches.
    });
    addTearDown(flakyRelay.close);

    final PrivateClawSessionClient client = PrivateClawSessionClient(
      _inviteFor(flakyRelay, 'quiet-host'),
      identity: PrivateClawIdentity(
        appId: 'app-one',
        createdAt: DateTime.utc(2030, 1, 1),
      ),
      attachTimeout: _shortDeadline,
      welcomeTimeout: _shortDeadline,
    );
    final _Recording recording = _Recording(client);
    addTearDown(recording.dispose);

    await client.connect();
    await welcomed.future;
    // 1 s reconnect delay, then the attach deadline on the silent socket,
    // then the 2 s backoff before the next attempt.
    await Future<void>.delayed(const Duration(milliseconds: 4000));

    expect(recording.hasWelcome(), isTrue);
    expect(
      recording.events.any(
        (PrivateClawSessionEvent event) => event.reasonCode == 'attach_timeout',
      ),
      isFalse,
    );
    expect(recording.hasStatus(PrivateClawSessionStatus.reconnecting), isTrue);
    expect(flakyRelay.connectionCount, greaterThanOrEqualTo(3));
  });
}
