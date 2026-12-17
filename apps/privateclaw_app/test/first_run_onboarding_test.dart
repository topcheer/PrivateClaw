import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privateclaw_app/l10n/app_localizations.dart';
import 'package:privateclaw_app/main.dart';
import 'package:privateclaw_app/models/chat_message.dart';
import 'package:privateclaw_app/models/privateclaw_participant.dart';
import 'package:privateclaw_app/models/privateclaw_slash_command.dart';
import 'package:privateclaw_app/services/privateclaw_app_preferences.dart';
import 'package:privateclaw_app/services/privateclaw_session_client.dart';
import 'package:privateclaw_app/store_screenshot_preview.dart';
import 'package:privateclaw_app/widgets/first_run_onboarding.dart';
import 'package:url_launcher/url_launcher.dart';

import 'test_support/in_memory_fakes.dart';
import 'test_support/privateclaw_directory_overrides.dart';

Finder _key(String key) => find.byKey(ValueKey<String>(key));

AppLocalizations _l10n(WidgetTester tester) {
  return AppLocalizations.of(tester.element(find.byType(FirstRunOnboarding)))!;
}

void main() {
  group('first-run onboarding', () {
    late PrivateClawUrlLauncher? originalLauncher;
    late List<Uri> launched;
    late InMemoryAppPreferences preferences;

    setUp(() {
      installPrivateClawTestDirectoryOverrides();
      preferences = installPrivateClawInMemoryStores();
      originalLauncher = privateClawWebsiteLauncher;
      launched = <Uri>[];
      privateClawWebsiteLauncher = (Uri uri, {LaunchMode? mode}) async {
        launched.add(uri);
        return true;
      };
    });

    tearDown(() {
      privateClawWebsiteLauncher = originalLauncher!;
    });

    bool completedFlag() =>
        preferences.flags[
            PrivateClawAppPreferences.firstRunOnboardingCompletedKey] ==
        true;

    testWidgets('first launch shows the tour before the pairing screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();

      expect(_key('first-run-onboarding'), findsOneWidget);
      expect(_key('onboarding-page-0'), findsOneWidget);
      expect(find.text(_l10n(tester).onboardingPage1Title), findsOneWidget);
      expect(_key('onboarding-next'), findsOneWidget);
      expect(_key('onboarding-finish'), findsNothing);
      expect(
        _key('invite-input-field'),
        findsNothing,
        reason: 'the tour covers the pairing screen until it is done',
      );
      expect(_key('empty-state-onboarding'), findsNothing);
    });

    testWidgets('Continue walks the pages, Get started lands on pairing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();
      final AppLocalizations l10n = _l10n(tester);

      await tester.tap(_key('onboarding-next'));
      await tester.pumpAndSettle();
      expect(_key('onboarding-page-1'), findsOneWidget);
      expect(find.text(l10n.onboardingPage2Title), findsOneWidget);
      expect(_key('onboarding-get-privateclaw'), findsOneWidget);
      expect(find.text(l10n.getPrivateClawButton), findsOneWidget);

      await tester.tap(_key('onboarding-next'));
      await tester.pumpAndSettle();
      expect(_key('onboarding-page-2'), findsOneWidget);
      expect(find.text(l10n.onboardingPage3Title), findsOneWidget);
      expect(find.text(l10n.onboardingPointNoAccount), findsOneWidget);
      expect(find.text(l10n.onboardingPointEncrypted), findsOneWidget);
      expect(find.text(l10n.onboardingPointOpenSource), findsOneWidget);
      expect(_key('onboarding-skip'), findsNothing);
      expect(_key('onboarding-finish'), findsOneWidget);

      await tester.tap(_key('onboarding-finish'));
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsNothing);
      expect(_key('invite-input-field'), findsOneWidget);
      expect(_key('empty-state-onboarding'), findsOneWidget);
      expect(completedFlag(), isTrue);
    });

    testWidgets(
      'Skip dismisses the tour, persists, and stays away on relaunch',
      (WidgetTester tester) async {
        await tester.pumpWidget(const PrivateClawApp());
        await tester.pumpAndSettle();
        expect(_key('first-run-onboarding'), findsOneWidget);

        await tester.tap(_key('onboarding-skip'));
        await tester.pumpAndSettle();
        expect(_key('first-run-onboarding'), findsNothing);
        expect(_key('invite-input-field'), findsOneWidget);
        expect(completedFlag(), isTrue);

        // A fresh app instance with the same preferences must not show it
        // again.
        await tester.pumpWidget(const PrivateClawApp());
        await tester.pumpAndSettle();
        expect(_key('first-run-onboarding'), findsNothing);
        expect(_key('invite-input-field'), findsOneWidget);
        expect(
          _key('empty-state-replay-intro'),
          findsOneWidget,
          reason: 'the first-run screen offers to replay the tour',
        );
      },
    );

    testWidgets('Watch the intro again reopens the tour', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();
      await tester.tap(_key('onboarding-skip'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(_key('empty-state-replay-intro'));
      await tester.pumpAndSettle();
      await tester.tap(_key('empty-state-replay-intro'));
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsOneWidget);
      expect(_key('onboarding-page-0'), findsOneWidget);

      await tester.tap(_key('onboarding-skip'));
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsNothing);
    });

    testWidgets('page 2 opens the PrivateClaw website', (WidgetTester tester) async {
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();
      await tester.tap(_key('onboarding-next'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(_key('onboarding-get-privateclaw'));
      await tester.pumpAndSettle();
      await tester.tap(_key('onboarding-get-privateclaw'));
      await tester.pumpAndSettle();
      expect(launched, hasLength(1));
      expect(launched.single.host, isNotEmpty);
      expect(
        _key('first-run-onboarding'),
        findsOneWidget,
        reason: 'opening the site must not dismiss the tour',
      );
    });

    testWidgets('arrow keys move between pages', (WidgetTester tester) async {
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_key('onboarding-page-1'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(_key('onboarding-page-0'), findsOneWidget);
    });

    testWidgets('store screenshot preview mode never shows the tour', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const PrivateClawApp(
          screenshotConfig: StoreScreenshotConfig(
            localeOverride: Locale('en'),
            previewData: PrivateClawPreviewData(
              inviteInput: '',
              status: PrivateClawSessionStatus.idle,
              statusText: '',
              isPairingPanelCollapsed: false,
              participants: <PrivateClawParticipant>[],
              availableCommands: <PrivateClawSlashCommand>[],
              messages: <ChatMessage>[],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsNothing);
    });
  });
}
