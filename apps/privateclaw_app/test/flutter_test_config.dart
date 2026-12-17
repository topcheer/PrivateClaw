import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file in this directory.
///
/// The macOS menu bar (PlatformMenuBar) sends its items over
/// SystemChannels.menu. The test shell has no plugin on the other side, so
/// acknowledge those calls instead of surfacing MissingPluginException.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();
  binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.menu,
    (MethodCall call) async => null,
  );
  await testMain();
}
