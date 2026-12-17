import 'package:flutter_test/flutter_test.dart';
import 'package:privateclaw_app/main.dart';
import 'package:privateclaw_app/models/privateclaw_identity.dart';
import 'package:privateclaw_app/models/privateclaw_invite.dart';
import 'package:privateclaw_app/services/privateclaw_active_session_store.dart';
import 'package:privateclaw_app/services/privateclaw_app_preferences.dart';

/// Session store that never touches disk, so widget tests running under
/// FakeAsync (where real file IO never completes) can drive the app shell.
class InMemoryActiveSessionStore extends PrivateClawActiveSessionStore {
  @override
  Future<PrivateClawActiveSessionRecord?> load() async => null;

  @override
  Future<List<PrivateClawActiveSessionRecord>> loadAll() async =>
      <PrivateClawActiveSessionRecord>[];

  @override
  Future<void> save({
    required PrivateClawInvite invite,
    required PrivateClawIdentity identity,
  }) async {}

  @override
  Future<void> clearCurrent() async {}

  @override
  Future<void> remove(String sessionId) async {}

  @override
  Future<void> clear() async {}
}

/// Preferences that live in a map instead of a JSON file.
class InMemoryAppPreferences extends PrivateClawAppPreferences {
  InMemoryAppPreferences([Map<String, bool>? initialFlags])
    : flags = <String, bool>{...?initialFlags};

  final Map<String, bool> flags;

  @override
  Future<bool> flag(String key) async => flags[key] == true;

  @override
  Future<void> setFlag(String key, bool value) async {
    flags[key] = value;
  }
}

/// Points the app's stores at in-memory fakes for one test and restores the
/// real factories afterwards. Returns the preferences fake so tests can seed
/// or inspect flags.
InMemoryAppPreferences installPrivateClawInMemoryStores({
  Map<String, bool>? initialFlags,
}) {
  final PrivateClawActiveSessionStoreFactory originalSessionStoreFactory =
      privateClawActiveSessionStoreFactory;
  final PrivateClawAppPreferencesFactory originalPreferencesFactory =
      privateClawAppPreferencesFactory;
  final InMemoryAppPreferences preferences = InMemoryAppPreferences(
    initialFlags,
  );

  privateClawActiveSessionStoreFactory = InMemoryActiveSessionStore.new;
  privateClawAppPreferencesFactory = () => preferences;

  addTearDown(() {
    privateClawActiveSessionStoreFactory = originalSessionStoreFactory;
    privateClawAppPreferencesFactory = originalPreferencesFactory;
  });
  return preferences;
}
