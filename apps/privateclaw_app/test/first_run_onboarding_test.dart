import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privateclaw_app/l10n/app_localizations.dart';
import 'package:privateclaw_app/main.dart';
import 'package:privateclaw_app/models/chat_message.dart';
import 'package:privateclaw_app/models/privateclaw_identity.dart';
import 'package:privateclaw_app/models/privateclaw_invite.dart';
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

PrivateClawInvite _liveInvite() => PrivateClawInvite(
  version: 1,
  sessionId: 'onboarding-live-session',
  sessionKey: 'dXhfb25ib2FyZGluZ19saXZlX3Nlc3Npb25fa2V5XzEyMzQ1Njc4OTA',
  appWsUrl:
      'wss://relay.privateclaw.us/ws/app?sessionId=onboarding-live-session',
  expiresAt: DateTime.utc(2030, 1, 1),
  groupMode: false,
);

// flutter_test reports the android platform by default; the menu tests opt
// into macOS (the only platform with the native menu bar) in their body.
void _runAsMacOS() {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

/// Finds the Help menu item that replays the tour.
PlatformMenuItem _replayMenuItem(WidgetTester tester) {
  final PlatformMenuBar bar = tester.widget<PlatformMenuBar>(
    find.byKey(const ValueKey<String>('app-platform-menu-bar')),
  );
  final PlatformMenu help = bar.menus
      .cast<PlatformMenu>()
      .firstWhere((PlatformMenu menu) => menu.label == 'Help');
  return help.menus
      .cast<PlatformMenuItem>()
      .firstWhere((PlatformMenuItem item) => item.label == 'Watch the intro again');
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

    testWidgets('Help menu offers the tour again; standard menus stay intact',
        (WidgetTester tester) async {
      _runAsMacOS();
      await tester.pumpWidget(const PrivateClawApp());
      await tester.pumpAndSettle();
      final AppLocalizations l10n = _l10n(tester);
      final MaterialLocalizations material = MaterialLocalizations.of(
        tester.element(find.byType(FirstRunOnboarding)),
      );

      final PlatformMenuBar bar = tester.widget<PlatformMenuBar>(
        find.byKey(const ValueKey<String>('app-platform-menu-bar')),
      );
      final List<PlatformMenu> menus = bar.menus.cast<PlatformMenu>();
      final Map<String, PlatformMenu> byTitle = <String, PlatformMenu>{
        for (final PlatformMenu menu in menus) menu.label: menu,
      };
      expect(
        byTitle.keys,
        containsAll(<String>[
          l10n.menuEditTitle,
          l10n.menuWindowTitle,
          l10n.menuHelpTitle,
        ]),
      );

      // Application menu keeps the platform-provided entries.
      expect(
        menus.first.menus
            .whereType<PlatformProvidedMenuItem>()
            .map((PlatformProvidedMenuItem item) => item.type),
        containsAll(<PlatformProvidedMenuItemType>[
          PlatformProvidedMenuItemType.about,
          PlatformProvidedMenuItemType.hide,
          PlatformProvidedMenuItemType.quit,
        ]),
      );

      // Edit menu: undo/redo/cut/copy/paste/select all with their shortcuts
      // and a handler, so composer editing keys keep working.
      final PlatformMenu edit = byTitle[l10n.menuEditTitle]!;
      final List<PlatformMenuItem> editItems = edit.menus
          .cast<PlatformMenuItem>()
          .where((PlatformMenuItem item) => item is! PlatformProvidedMenuItem)
          .toList();
      expect(
        editItems.map((PlatformMenuItem item) => item.label),
        orderedEquals(<String>[
          l10n.menuUndo,
          l10n.menuRedo,
          material.cutButtonLabel,
          material.copyButtonLabel,
          material.pasteButtonLabel,
          material.selectAllButtonLabel,
        ]),
      );
      for (final PlatformMenuItem item in editItems) {
        expect(item.shortcut, isNotNull, reason: '${item.label} has a key equivalent');
        expect(item.onSelected, isNotNull, reason: '${item.label} has a handler');
      }

      // Window menu keeps the platform-provided entries.
      expect(
        byTitle[l10n.menuWindowTitle]!.menus
            .whereType<PlatformProvidedMenuItem>()
            .map((PlatformProvidedMenuItem item) => item.type),
        containsAll(<PlatformProvidedMenuItemType>[
          PlatformProvidedMenuItemType.minimizeWindow,
          PlatformProvidedMenuItemType.zoomWindow,
        ]),
      );

      // Help menu: the tour.
      final PlatformMenuItem replay = _replayMenuItem(tester);
      expect(replay.label, l10n.onboardingReplay);
      expect(replay.onSelected, isNotNull);
    });

    testWidgets('Help menu replays the tour over a live session and returns to the chat',
        (WidgetTester tester) async {
      _runAsMacOS();
      final DateTime now = DateTime.now();
      await tester.pumpWidget(
        PrivateClawApp(
          screenshotConfig: StoreScreenshotConfig(
            localeOverride: const Locale('en'),
            previewData: PrivateClawPreviewData(
              status: PrivateClawSessionStatus.active,
              statusText: 'Encrypted chat is active.',
              invite: _liveInvite(),
              identity: PrivateClawIdentity(
                appId: 'app-me',
                createdAt: now,
                displayName: 'Mei',
              ),
              isPairingPanelCollapsed: true,
              messages: <ChatMessage>[
                ChatMessage(
                  id: 'live-1',
                  sender: ChatSender.assistant,
                  text: 'Hello from the host',
                  sentAt: now,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hello from the host').hitTestable(), findsOneWidget);
      expect(_key('first-run-onboarding'), findsNothing);

      _replayMenuItem(tester).onSelected!();
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsOneWidget);
      expect(_key('onboarding-page-0'), findsOneWidget);
      expect(
        find.text('Hello from the host').hitTestable(),
        findsNothing,
        reason: 'the tour covers the chat while it is open',
      );

      await tester.tap(_key('onboarding-skip'));
      await tester.pumpAndSettle();
      expect(_key('first-run-onboarding'), findsNothing);
      expect(find.text('Hello from the host').hitTestable(), findsOneWidget);
      expect(
        _key('invite-input-field').hitTestable(),
        findsNothing,
        reason: 'the collapsed live session stays collapsed',
      );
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
