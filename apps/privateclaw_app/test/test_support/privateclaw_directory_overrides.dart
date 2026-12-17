import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:privateclaw_app/services/privateclaw_app_directories.dart';
import 'package:privateclaw_app/services/privateclaw_app_preferences.dart';

/// Points the app's directories at a fresh temp directory for a test.
///
/// By default the first-launch tour is marked as already completed so tests
/// that exercise the pairing screen directly start there; pass
/// [firstRunOnboardingCompleted] as false to test the tour itself.
void installPrivateClawTestDirectoryOverrides({
  bool firstRunOnboardingCompleted = true,
}) {
  final PrivateClawDirectoryProvider? originalApplicationSupportProvider =
      privateClawApplicationSupportDirectoryProvider;
  final PrivateClawDirectoryProvider? originalTemporaryProvider =
      privateClawTemporaryDirectoryProvider;
  final Directory directory = Directory.systemTemp.createTempSync(
    'privateclaw-test-',
  );

  privateClawApplicationSupportDirectoryProvider = () async => directory;
  privateClawTemporaryDirectoryProvider = () async => directory;

  if (firstRunOnboardingCompleted) {
    File(
      '${directory.path}/privateclaw_preferences.json',
    ).writeAsStringSync(
      jsonEncode(<String, dynamic>{
        PrivateClawAppPreferences.firstRunOnboardingCompletedKey: true,
      }),
    );
  }

  addTearDown(() async {
    privateClawApplicationSupportDirectoryProvider =
        originalApplicationSupportProvider;
    privateClawTemporaryDirectoryProvider = originalTemporaryProvider;
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  });
}
