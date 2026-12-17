import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;

import '../models/chat_attachment.dart';
import '../models/chat_message.dart';
import '../models/privateclaw_identity.dart';
import '../models/privateclaw_invite.dart';
import '../models/privateclaw_participant.dart';
import '../models/privateclaw_slash_command.dart';
import 'privateclaw_crypto.dart';

const Duration _connectTimeout = Duration(seconds: 15);

/// How long the relay gets to confirm `relay:attached` once the socket is
/// open. The connect timeout only covers the socket handshake, so without
/// this a relay or proxy that accepts the WebSocket but never answers would
/// leave the join screen spinning forever.
const Duration _attachTimeout = Duration(seconds: 15);

/// How long the room host gets to answer the encrypted hello. The relay only
/// checks that the host's socket is alive; a sleeping host computer never
/// answers, and a first-time join must not wait on it indefinitely.
const Duration _welcomeTimeout = Duration(seconds: 30);
const Duration _pingInterval = Duration(seconds: 20);
const Duration _initialReconnectDelay = Duration(seconds: 1);
const Duration _maxReconnectDelay = Duration(seconds: 30);
const Set<String> _terminalRelayErrorCodes = <String>{
  'unknown_session',
  'session_expired',
};

/// Relay errors that mean a join cannot succeed right now: the host computer
/// is offline (`provider_not_ready` while it registers, `provider_unavailable`
/// once its connection has dropped), or the room is open in another app. A
/// first-time join stops with a message the user can act on instead of
/// reconnecting forever; a live session that drops keeps reconnecting as before.
const Set<String> _joinBlockingRelayErrorCodes = <String>{
  'provider_not_ready',
  'provider_unavailable',
  'session_in_use',
};

enum PrivateClawSessionStatus {
  idle,
  connecting,
  reconnecting,
  relayAttached,
  active,
  closed,
  error,
}

enum PrivateClawSessionNotice {
  connectingRelay,
  relayAttached,
  connectionError,
  sessionClosed,
  relayError,
  unknownRelayEvent,
  unknownPayload,
  welcome,
}

typedef PrivateClawPushTokenProvider = Future<String?> Function();

class PrivateClawSessionEvent {
  const PrivateClawSessionEvent({
    this.message,
    this.notice,
    this.details,
    this.reasonCode,
    this.connectionStatus,
    this.updatedInvite,
    this.commands,
    this.renewedExpiresAt,
    this.renewedReplyTo,
    this.participants,
    this.assignedIdentity,
    this.isTyping,
    this.typingReplyTo,
  });

  final ChatMessage? message;
  final PrivateClawSessionNotice? notice;
  final String? details;
  final String? reasonCode;
  final PrivateClawSessionStatus? connectionStatus;
  final PrivateClawInvite? updatedInvite;
  final List<PrivateClawSlashCommand>? commands;
  final DateTime? renewedExpiresAt;
  final String? renewedReplyTo;
  final List<PrivateClawParticipant>? participants;
  final PrivateClawIdentity? assignedIdentity;
  final bool? isTyping;
  final String? typingReplyTo;
}

class PrivateClawSessionClient {
  PrivateClawSessionClient(
    this.invite, {
    required PrivateClawIdentity identity,
    this.pushTokenProvider,
    this.attachTimeout = _attachTimeout,
    this.welcomeTimeout = _welcomeTimeout,
  }) : _identity = identity;

  PrivateClawInvite invite;
  PrivateClawIdentity _identity;
  final PrivateClawPushTokenProvider? pushTokenProvider;

  /// Deadline for `relay:attached` after the socket opens; see [_attachTimeout].
  final Duration attachTimeout;

  /// Deadline for the host's `server_welcome` after `relay:attached`.
  final Duration welcomeTimeout;
  final StreamController<PrivateClawSessionEvent> _eventsController =
      StreamController<PrivateClawSessionEvent>.broadcast();

  Stream<PrivateClawSessionEvent> get events => _eventsController.stream;

  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  PrivateClawCrypto? _crypto;
  Timer? _reconnectTimer;
  Timer? _attachTimer;
  Timer? _welcomeTimer;

  /// Whether this client ever reached a live session. Decides whether a
  /// failed attach ends the join or falls back to the reconnect loop.
  bool _sawWelcome = false;

  /// Whether the current socket received the host's welcome; reset per socket.
  bool _welcomeSeenOnSocket = false;
  bool _disposed = false;
  bool _sawTerminalClose = false;
  bool _hasEstablishedSession = false;
  int _messageCounter = 0;
  int _connectionGeneration = 0;
  Duration _reconnectDelay = _initialReconnectDelay;
  String? _registeredPushToken;

  PrivateClawIdentity get identity => _identity;

  Future<void> connect() async {
    if (_disposed) {
      throw StateError('PrivateClaw session client has been disposed.');
    }

    _sawTerminalClose = false;
    _hasEstablishedSession = false;
    await _resetCrypto(invite.sessionKey);
    await _openSocket(PrivateClawSessionStatus.connecting);
  }

  Future<void> _openSocket(PrivateClawSessionStatus statusValue) async {
    if (_disposed) {
      return;
    }
    if (_channel != null &&
        statusValue == PrivateClawSessionStatus.connecting) {
      return;
    }

    _connectionGeneration += 1;
    final int generation = _connectionGeneration;

    await _subscription?.cancel();
    _subscription = null;
    _channel = null;
    _cancelDeadlineTimers();
    _welcomeSeenOnSocket = false;

    _emitEvent(
      PrivateClawSessionEvent(
        notice: PrivateClawSessionNotice.connectingRelay,
        connectionStatus: statusValue,
      ),
    );

    final IOWebSocketChannel channel = IOWebSocketChannel.connect(
      _buildSocketUri(),
      pingInterval: _pingInterval,
      connectTimeout: _connectTimeout,
    );
    _channel = channel;
    _subscription = channel.stream.listen(
      (dynamic rawMessage) {
        unawaited(_handleRawMessage(rawMessage, generation));
      },
      onError: (Object error, StackTrace stackTrace) {
        _handleSocketError(error, generation);
      },
      onDone: () {
        _handleSocketDone(generation);
      },
      cancelOnError: false,
    );

    // The connect timeout above only covers the socket handshake. Once the
    // socket is open, bound the wait for the relay's confirmation separately
    // so a relay that accepts the connection but stays silent cannot keep the
    // join screen spinning indefinitely.
    unawaited(
      channel.ready.then(
        (void _) => _startAttachTimer(generation),
        onError: (Object error, StackTrace stackTrace) {
          // The stream listener already surfaces connection failures.
        },
      ),
    );
  }

  void _handleSocketError(Object error, int generation) {
    if (_disposed ||
        _sawTerminalClose ||
        generation != _connectionGeneration ||
        _eventsController.isClosed) {
      return;
    }
    if (_hasEstablishedSession) {
      return;
    }

    _cancelDeadlineTimers();
    _emitEvent(
      PrivateClawSessionEvent(
        notice: PrivateClawSessionNotice.connectionError,
        details: error.toString(),
        connectionStatus: PrivateClawSessionStatus.error,
      ),
    );
  }

  void _handleSocketDone(int generation) {
    if (_disposed ||
        _sawTerminalClose ||
        generation != _connectionGeneration ||
        _eventsController.isClosed) {
      return;
    }

    _cancelDeadlineTimers();
    _channel = null;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || _sawTerminalClose || _reconnectTimer != null) {
      return;
    }

    final Duration delay = _reconnectDelay;
    _emitEvent(
      const PrivateClawSessionEvent(
        notice: PrivateClawSessionNotice.connectingRelay,
        connectionStatus: PrivateClawSessionStatus.reconnecting,
      ),
    );

    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      unawaited(_openSocket(PrivateClawSessionStatus.reconnecting));
    });

    final int nextDelayMs = math.min(
      _maxReconnectDelay.inMilliseconds,
      _reconnectDelay.inMilliseconds * 2,
    );
    _reconnectDelay = Duration(milliseconds: nextDelayMs);
  }

  void _cancelDeadlineTimers() {
    _attachTimer?.cancel();
    _attachTimer = null;
    _welcomeTimer?.cancel();
    _welcomeTimer = null;
  }

  void _startAttachTimer(int generation) {
    if (_disposed || generation != _connectionGeneration) {
      return;
    }
    _attachTimer?.cancel();
    _attachTimer = Timer(attachTimeout, () {
      _attachTimer = null;
      _handleAttachTimeout(generation);
    });
  }

  void _startWelcomeTimer(int generation) {
    if (_disposed || generation != _connectionGeneration) {
      return;
    }
    _attachTimer?.cancel();
    _attachTimer = null;
    _welcomeTimer?.cancel();
    _welcomeTimer = Timer(welcomeTimeout, () {
      _welcomeTimer = null;
      _handleWelcomeTimeout(generation);
    });
  }

  void _handleAttachTimeout(int generation) {
    if (_disposed ||
        _sawTerminalClose ||
        generation != _connectionGeneration ||
        _eventsController.isClosed) {
      return;
    }
    _failBeforeWelcome(
      generation,
      reasonCode: 'attach_timeout',
      message:
          'The relay accepted the connection but never confirmed the room.',
    );
  }

  void _handleWelcomeTimeout(int generation) {
    if (_disposed ||
        _sawTerminalClose ||
        _welcomeSeenOnSocket ||
        generation != _connectionGeneration ||
        _eventsController.isClosed) {
      return;
    }
    _failBeforeWelcome(
      generation,
      reasonCode: 'handshake_timeout',
      message: 'The room host did not finish the encrypted handshake.',
    );
  }

  /// Ends a connection that never reached the host. A first-time join stops
  /// for good with a reason the UI can explain; a live session that is being
  /// re-established drops the silent socket and reconnects as usual.
  void _failBeforeWelcome(
    int generation, {
    required String reasonCode,
    required String message,
  }) {
    _cancelDeadlineTimers();
    final bool liveSession = _sawWelcome;
    if (!liveSession) {
      _sawTerminalClose = true;
      _hasEstablishedSession = false;
    }
    unawaited(() async {
      await _closeSocketQuietly();
      if (liveSession) {
        _scheduleReconnect();
        return;
      }
      _emitEvent(
        PrivateClawSessionEvent(
          notice: PrivateClawSessionNotice.connectionError,
          details: message,
          reasonCode: reasonCode,
          connectionStatus: PrivateClawSessionStatus.error,
        ),
      );
    }());
  }

  Future<void> _closeSocketQuietly() async {
    await _subscription?.cancel();
    _subscription = null;
    final IOWebSocketChannel? channel = _channel;
    _channel = null;
    try {
      await channel?.sink.close(status.normalClosure);
    } catch (_) {
      // The socket may already be closing; nothing is left to shut down.
    }
  }

  Future<void> _handleRawMessage(dynamic rawMessage, int generation) async {
    if (_disposed ||
        generation != _connectionGeneration ||
        rawMessage is! String) {
      return;
    }

    final Object? decoded = jsonDecode(rawMessage);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Relay event must be a JSON object.');
    }

    switch (decoded['type']) {
      case 'relay:attached':
        final String? expiresAt = decoded['expiresAt'] as String?;
        if (expiresAt != null && expiresAt.isNotEmpty) {
          invite = invite.copyWith(expiresAt: _parseTimestamp(expiresAt));
        }
        _hasEstablishedSession = true;
        _reconnectDelay = _initialReconnectDelay;
        _startWelcomeTimer(generation);
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.relayAttached,
            connectionStatus: PrivateClawSessionStatus.relayAttached,
            updatedInvite: invite,
          ),
        );
        await _sendEncrypted(<String, Object?>{
          'kind': 'client_hello',
          'appVersion': 'privateclaw_flutter/0.1.0',
          'appId': _identity.appId,
          'deviceLabel': 'PrivateClaw',
          'supportsThinkingTrace': true,
          'supportsTypingIndicator': true,
          if (_identity.displayName != null)
            'displayName': _identity.displayName,
          'sentAt': DateTime.now().toUtc().toIso8601String(),
        });
        unawaited(_registerPushTokenIfAvailable(force: true));
        return;
      case 'relay:frame':
        final Object? envelope = decoded['envelope'];
        if (envelope is! Map<String, dynamic>) {
          throw const FormatException(
            'Relay frame is missing an encrypted envelope.',
          );
        }
        final Map<String, dynamic> payload = await _crypto!.decrypt(envelope);
        await _handlePayload(payload);
        return;
      case 'relay:error':
        final Object? message = decoded['message'];
        final String errorCode = (decoded['code'] ?? 'unknown_error')
            .toString()
            .trim();
        final bool isTerminalRelayError = _terminalRelayErrorCodes.contains(
          errorCode,
        );
        // A host that is offline (not registered yet, or its connection has
        // dropped), or a room open in another app, ends a first-time join with
        // a message the user can act on. A live session that drops keeps
        // reconnecting as before.
        final bool endsJoin =
            isTerminalRelayError ||
            (!_sawWelcome && _joinBlockingRelayErrorCodes.contains(errorCode));
        _cancelDeadlineTimers();
        if (endsJoin) {
          _sawTerminalClose = true;
          _hasEstablishedSession = false;
        }
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.relayError,
            details: (message ?? errorCode).toString(),
            reasonCode: errorCode,
            connectionStatus: isTerminalRelayError
                ? PrivateClawSessionStatus.closed
                : PrivateClawSessionStatus.error,
          ),
        );
        return;
      case 'relay:session_closed':
        final Object? reason = decoded['reason'];
        _sawTerminalClose = true;
        _hasEstablishedSession = false;
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.sessionClosed,
            details: (reason ?? 'unknown_reason').toString(),
            reasonCode: (reason ?? 'unknown_reason').toString(),
            connectionStatus: PrivateClawSessionStatus.closed,
          ),
        );
        await dispose(notifyRemote: false);
        return;
      default:
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.unknownRelayEvent,
            details: (decoded['type'] ?? 'unknown_event').toString(),
            connectionStatus: PrivateClawSessionStatus.error,
          ),
        );
    }
  }

  Future<void> _handlePayload(Map<String, dynamic> payload) async {
    final Object? kind = payload['kind'];
    _logReceivedPayload(payload);
    switch (kind) {
      case 'server_welcome':
        _sawWelcome = true;
        _welcomeSeenOnSocket = true;
        _cancelDeadlineTimers();
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.welcome,
            details: payload['message'] as String?,
            connectionStatus: PrivateClawSessionStatus.active,
          ),
        );
        return;
      case 'assistant_message':
        _emitEvent(
          PrivateClawSessionEvent(
            message: ChatMessage(
              id: payload['messageId'] as String? ?? _nextLocalMessageId(),
              sender: ChatSender.assistant,
              text: payload['text'] as String? ?? '',
              sentAt: _parseTimestamp(payload['sentAt'] as String?),
              replyTo: payload['replyTo'] as String?,
              isPending: payload['pending'] as bool? ?? false,
              attachments: _parseAttachments(payload['attachments']),
            ),
          ),
        );
        return;
      case 'thinking_message':
        _emitEvent(
          PrivateClawSessionEvent(
            message: ChatMessage(
              id: payload['messageId'] as String? ?? _nextLocalMessageId(),
              sender: ChatSender.assistant,
              text: '',
              sentAt: _parseTimestamp(payload['sentAt'] as String?),
              replyTo: payload['replyTo'] as String?,
              thinkingStatus: _parseThinkingStatus(payload['status']),
              thinkingSummary: payload['summary'] as String? ?? '',
              thinkingEntries: _parseThinkingEntries(payload['entries']),
            ),
          ),
        );
        return;
      case 'participant_message':
        final String senderAppId =
            payload['senderAppId'] as String? ?? 'unknown-app';
        final String senderDisplayName =
            payload['senderDisplayName'] as String? ?? senderAppId;
        final String messageId =
            payload['messageId'] as String? ?? _nextLocalMessageId();
        final bool isOwnMessage = senderAppId == _identity.appId;
        _emitEvent(
          PrivateClawSessionEvent(
            message: ChatMessage(
              id: messageId,
              sender: ChatSender.user,
              text: payload['text'] as String? ?? '',
              sentAt: _parseTimestamp(payload['sentAt'] as String?),
              replyTo: payload['clientMessageId'] as String?,
              attachments: _parseAttachments(payload['attachments']),
              isOwnMessage: isOwnMessage,
              senderId: senderAppId,
              senderLabel: senderDisplayName,
            ),
          ),
        );
        return;
      case 'system_message':
        final String message = payload['message'] as String? ?? '';
        _emitEvent(
          PrivateClawSessionEvent(
            message: ChatMessage(
              id: payload['messageId'] as String? ?? _nextLocalMessageId(),
              sender: ChatSender.system,
              text: message,
              sentAt: _parseTimestamp(payload['sentAt'] as String?),
              replyTo: payload['replyTo'] as String?,
            ),
          ),
        );
        return;
      case 'provider_capabilities':
        invite = invite.copyWith(
          expiresAt: _parseTimestamp(payload['expiresAt'] as String?),
          groupMode: payload['groupMode'] as bool? ?? invite.groupMode,
          providerLabel:
              payload['providerLabel'] as String? ?? invite.providerLabel,
        );
        PrivateClawIdentity? assignedIdentity;
        final String? currentAppId = payload['currentAppId'] as String?;
        final String? currentDisplayName =
            payload['currentDisplayName'] as String?;
        if (currentAppId == _identity.appId &&
            currentDisplayName != null &&
            currentDisplayName.isNotEmpty &&
            currentDisplayName != _identity.displayName) {
          _identity = _identity.copyWith(displayName: currentDisplayName);
          assignedIdentity = _identity;
        }
        _emitEvent(
          PrivateClawSessionEvent(
            connectionStatus: PrivateClawSessionStatus.active,
            updatedInvite: invite,
            commands: _parseCommands(payload['commands']),
            participants: _parseParticipants(payload['participants']),
            assignedIdentity: assignedIdentity,
          ),
        );
        return;
      case 'session_renewed':
        final DateTime expiresAt = _parseTimestamp(
          payload['expiresAt'] as String?,
        );
        final String newSessionKey = payload['newSessionKey'] as String? ?? '';
        if (newSessionKey.isEmpty) {
          throw const FormatException(
            'Session renewal payload is missing the next session key.',
          );
        }
        invite = invite.copyWith(
          sessionKey: newSessionKey,
          expiresAt: expiresAt,
        );
        await _resetCrypto(newSessionKey);
        _emitEvent(
          PrivateClawSessionEvent(
            connectionStatus: PrivateClawSessionStatus.active,
            updatedInvite: invite,
            renewedExpiresAt: expiresAt,
            renewedReplyTo: payload['replyTo'] as String?,
          ),
        );
        await _sendEncrypted(<String, Object?>{
          'kind': 'client_hello',
          'appVersion': 'privateclaw_flutter/0.1.0',
          'appId': _identity.appId,
          'deviceLabel': 'PrivateClaw',
          'supportsThinkingTrace': true,
          'supportsTypingIndicator': true,
          if (_identity.displayName != null)
            'displayName': _identity.displayName,
          'sentAt': DateTime.now().toUtc().toIso8601String(),
        });
        return;
      case 'typing_indicator':
        final String state = payload['state'] as String? ?? 'idle';
        _emitEvent(
          PrivateClawSessionEvent(
            isTyping: state == 'typing',
            typingReplyTo: payload['replyTo'] as String?,
          ),
        );
        return;
      default:
        _emitEvent(
          PrivateClawSessionEvent(
            notice: PrivateClawSessionNotice.unknownPayload,
            details: (kind ?? 'unknown_payload').toString(),
            connectionStatus: PrivateClawSessionStatus.error,
          ),
        );
    }
  }

  void _logReceivedPayload(Map<String, dynamic> payload) {
    final String? kind = payload['kind'] as String?;
    switch (kind) {
      case 'participant_message':
        debugPrint(
          '[privateclaw-app] received participant_message '
          'sender=${payload['senderAppId'] ?? 'unknown-app'} '
          'messageId=${payload['messageId'] ?? 'unknown-message'}',
        );
        return;
      case 'assistant_message':
        debugPrint(
          '[privateclaw-app] received assistant_message '
          'messageId=${payload['messageId'] ?? 'unknown-message'} '
          'replyTo=${payload['replyTo'] ?? 'none'}',
        );
        return;
      case 'system_message':
        debugPrint(
          '[privateclaw-app] received system_message '
          'messageId=${payload['messageId'] ?? 'unknown-message'} '
          'severity=${payload['severity'] ?? 'unknown'}',
        );
        return;
      case 'thinking_message':
        debugPrint(
          '[privateclaw-app] received thinking_message '
          'messageId=${payload['messageId'] ?? 'unknown-message'} '
          'status=${payload['status'] ?? 'unknown'}',
        );
        return;
      case 'provider_capabilities':
        debugPrint(
          '[privateclaw-app] received provider_capabilities '
          'currentAppId=${payload['currentAppId'] ?? 'none'}',
        );
        return;
      case 'typing_indicator':
        debugPrint(
          '[privateclaw-app] received typing_indicator '
          'state=${payload['state'] ?? 'unknown'} '
          'replyTo=${payload['replyTo'] ?? 'none'}',
        );
        return;
    }
  }

  Future<void> sendUserMessage(
    String text, {
    List<ChatAttachment> attachments = const <ChatAttachment>[],
  }) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty && attachments.isEmpty) {
      return;
    }

    final DateTime sentAt = DateTime.now().toUtc();
    final String clientMessageId = _nextLocalMessageId();
    await _sendEncrypted(<String, Object?>{
      'kind': 'user_message',
      'text': trimmed,
      'clientMessageId': clientMessageId,
      'sentAt': sentAt.toIso8601String(),
      'appId': _identity.appId,
      if (_identity.displayName != null) 'displayName': _identity.displayName,
      if (attachments.isNotEmpty)
        'attachments': attachments
            .map((ChatAttachment attachment) => attachment.toPayload())
            .toList(growable: false),
    });

    if (_eventsController.isClosed) {
      return;
    }

    _emitEvent(
      PrivateClawSessionEvent(
        message: ChatMessage(
          id: clientMessageId,
          sender: ChatSender.user,
          text: trimmed,
          sentAt: sentAt,
          attachments: attachments,
          isPending: true,
          isOwnMessage: true,
          senderId: _identity.appId,
          senderLabel: _identity.displayName,
        ),
      ),
    );
  }

  Future<void> refreshPushRegistration() async {
    await _registerPushTokenIfAvailable(force: true);
  }

  Future<void> unregisterPushRegistration() async {
    _registeredPushToken = null;
    _sendControl(<String, Object?>{'type': 'app:unregister_push'});
  }

  Future<void> _sendEncrypted(Map<String, Object?> payload) async {
    final PrivateClawCrypto? crypto = _crypto;
    final IOWebSocketChannel? channel = _channel;
    if (crypto == null || channel == null) {
      throw StateError('PrivateClaw session is not connected.');
    }

    final Map<String, dynamic> envelope = await crypto.encrypt(payload);
    channel.sink.add(
      jsonEncode(<String, Object?>{'type': 'app:frame', 'envelope': envelope}),
    );
  }

  Future<void> _registerPushTokenIfAvailable({bool force = false}) async {
    final PrivateClawPushTokenProvider? provider = pushTokenProvider;
    debugPrint(
      '[privateclaw-app] attempting push registration '
      'session=${invite.sessionId} appId=${_identity.appId} hasProvider=${provider != null}',
    );
    if (provider == null) {
      debugPrint('[privateclaw-app] push registration skipped: no provider');
      return;
    }

    try {
      final String? token = (await provider())?.trim();
      if (token == null || token.isEmpty) {
        debugPrint(
          '[privateclaw-app] push registration skipped: token unavailable',
        );
        return;
      }
      if (!force && token == _registeredPushToken) {
        debugPrint(
          '[privateclaw-app] push registration skipped: token unchanged',
        );
        return;
      }

      debugPrint(
        '[privateclaw-app] registering push token '
        'session=${invite.sessionId} appId=${_identity.appId} tokenLength=${token.length}',
      );
      _sendControl(<String, Object?>{
        'type': 'app:register_push',
        'token': token,
      });
      _registeredPushToken = token;
    } catch (error, stackTrace) {
      debugPrint('[privateclaw-app] push registration failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _sendControl(Map<String, Object?> payload) {
    final IOWebSocketChannel? channel = _channel;
    if (channel == null) {
      return;
    }
    channel.sink.add(jsonEncode(payload));
  }

  Future<void> _resetCrypto(String sessionKey) async {
    _crypto = await PrivateClawCrypto.fromSession(
      sessionId: invite.sessionId,
      sessionKey: sessionKey,
    );
  }

  Uri _buildSocketUri() {
    final Uri baseUri = Uri.parse(invite.appWsUrl);
    final Map<String, String> queryParameters = <String, String>{
      ...baseUri.queryParameters,
      'appId': _identity.appId,
    };
    return baseUri.replace(queryParameters: queryParameters);
  }

  void _emitEvent(PrivateClawSessionEvent event) {
    if (_eventsController.isClosed) {
      return;
    }
    _eventsController.add(event);
  }

  Future<void> dispose({
    String reason = 'client_closed',
    bool notifyRemote = true,
  }) async {
    if (_disposed) {
      return;
    }
    _disposed = true;

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _cancelDeadlineTimers();

    if (notifyRemote) {
      try {
        await _sendEncrypted(<String, Object?>{
          'kind': 'session_close',
          'reason': reason,
          'appId': _identity.appId,
          'sentAt': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {
        // Best effort only during shutdown.
      }
    }

    await _subscription?.cancel();
    await _channel?.sink.close(status.normalClosure);
    _channel = null;
    if (!_eventsController.isClosed) {
      await _eventsController.close();
    }
  }

  List<ChatAttachment> _parseAttachments(Object? value) {
    if (value is! List<Object?>) {
      return const <ChatAttachment>[];
    }

    final List<ChatAttachment> attachments = <ChatAttachment>[];
    for (final Object? item in value) {
      try {
        attachments.add(ChatAttachment.fromPayload(item));
      } catch (_) {
        continue;
      }
    }
    return attachments;
  }

  List<ChatThinkingEntry> _parseThinkingEntries(Object? value) {
    if (value is! List<Object?>) {
      return const <ChatThinkingEntry>[];
    }

    final List<ChatThinkingEntry> entries = <ChatThinkingEntry>[];
    for (final Object? item in value) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final ChatThinkingEntryKind? kind = _parseThinkingEntryKind(item['kind']);
      if (kind == null) {
        continue;
      }
      entries.add(
        ChatThinkingEntry(
          id: item['id'] as String? ?? _nextLocalMessageId(),
          kind: kind,
          title: item['title'] as String? ?? '',
          text: item['text'] as String? ?? '',
          sentAt: _parseTimestamp(item['sentAt'] as String?),
          toolName: item['toolName'] as String?,
        ),
      );
    }
    return entries;
  }

  ChatThinkingStatus _parseThinkingStatus(Object? value) {
    switch (value) {
      case 'started':
        return ChatThinkingStatus.started;
      case 'streaming':
        return ChatThinkingStatus.streaming;
      case 'failed':
        return ChatThinkingStatus.failed;
      case 'completed':
      default:
        return ChatThinkingStatus.completed;
    }
  }

  ChatThinkingEntryKind? _parseThinkingEntryKind(Object? value) {
    switch (value) {
      case 'thought':
        return ChatThinkingEntryKind.thought;
      case 'action':
        return ChatThinkingEntryKind.action;
      case 'result':
        return ChatThinkingEntryKind.result;
      case 'error':
        return ChatThinkingEntryKind.error;
      default:
        return null;
    }
  }

  List<PrivateClawSlashCommand> _parseCommands(Object? value) {
    if (value is! List<Object?>) {
      return const <PrivateClawSlashCommand>[];
    }

    final List<PrivateClawSlashCommand> commands = <PrivateClawSlashCommand>[];
    for (final Object? item in value) {
      try {
        commands.add(PrivateClawSlashCommand.fromPayload(item));
      } catch (_) {
        continue;
      }
    }
    return commands;
  }

  List<PrivateClawParticipant> _parseParticipants(Object? value) {
    if (value is! List<Object?>) {
      return const <PrivateClawParticipant>[];
    }

    final List<PrivateClawParticipant> participants =
        <PrivateClawParticipant>[];
    for (final Object? item in value) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      try {
        participants.add(PrivateClawParticipant.fromJson(item));
      } catch (_) {
        continue;
      }
    }
    return participants;
  }

  DateTime _parseTimestamp(String? value) {
    if (value == null || value.isEmpty) {
      return DateTime.now().toUtc();
    }
    return DateTime.tryParse(value)?.toUtc() ?? DateTime.now().toUtc();
  }

  String _nextLocalMessageId() {
    _messageCounter += 1;
    return 'client-${DateTime.now().microsecondsSinceEpoch}-$_messageCounter';
  }
}
