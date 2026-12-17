// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Disconnect';

  @override
  String get disconnectConfirmTitle => 'Leave this room?';

  @override
  String get disconnectConfirmBody =>
      'You will need a new invite to come back, and the messages on this device will be cleared.';

  @override
  String get entryTitle => 'One-time private session';

  @override
  String get inviteInputLabel => 'Invite link or QR payload';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Scan QR code';

  @override
  String get connectSessionButton => 'Join session';

  @override
  String get showSessionQrButton => 'Show current QR';

  @override
  String get savedSessionsButton => 'Saved sessions';

  @override
  String get savedSessionsTitle => 'Saved sessions';

  @override
  String get savedSessionsEmpty => 'No saved sessions yet.';

  @override
  String get sessionSectionRoom => 'Room';

  @override
  String get sessionSectionMembers => 'Members';

  @override
  String get sessionSectionActions => 'Actions';

  @override
  String get sessionLabel => 'Session';

  @override
  String get expiresLabel => 'Expires';

  @override
  String get initialStatus =>
      'Scan a PrivateClaw QR code or paste an invite link to start a one-time session.';

  @override
  String get enterValidInvite =>
      'Paste or scan a valid PrivateClaw invite link.';

  @override
  String get connectingRelay => 'Connecting to the PrivateClaw relay…';

  @override
  String connectFailed(String error) {
    return 'Connect failed: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'End-to-end encrypted chat will appear here after the session connects.';

  @override
  String get emptyStateTitle => 'Scan your first invite';

  @override
  String get emptyStateBody =>
      'Rooms are created by PrivateClaw on your computer. Run /privateclaw there, then scan the one-time QR code it shows, or paste the invite link above.';

  @override
  String get getPrivateClawButton => 'Get PrivateClaw for desktop';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingPage1Title => 'Private chat with your own assistant';

  @override
  String get onboardingPage1Body =>
      'Hearth Room is the Mac client for PrivateClaw. It joins a room hosted on your own computer, so your messages reach an assistant you control.';

  @override
  String get onboardingPage2Title => 'Join with a one-time invite';

  @override
  String get onboardingPage2Body =>
      'The free PrivateClaw desktop app on your computer creates the room and shows a QR code. Scan it with your camera or paste the invite link.';

  @override
  String get onboardingPage3Title => 'No account. Encrypted end to end.';

  @override
  String get onboardingPage3Body =>
      'Messages are encrypted on your Mac and only the room host can read them. The relay just forwards ciphertext.';

  @override
  String get onboardingPointNoAccount => 'No account or sign-up';

  @override
  String get onboardingPointEncrypted => 'The relay only ever sees ciphertext';

  @override
  String get onboardingPointOpenSource => 'Open source, so you can audit it';

  @override
  String get onboardingReplay => 'Watch the intro again';

  @override
  String get menuEditTitle => 'Edit';

  @override
  String get menuWindowTitle => 'Window';

  @override
  String get menuHelpTitle => 'Help';

  @override
  String get menuUndo => 'Undo';

  @override
  String get menuRedo => 'Redo';

  @override
  String get sendHintActive => 'Send an encrypted message…';

  @override
  String get sendHintInactive => 'Wait for the session to finish connecting…';

  @override
  String get sendHintIdle => 'Join a room to start chatting…';

  @override
  String get connectStepRelay => 'Relay';

  @override
  String get connectStepHandshake => 'Handshake';

  @override
  String get connectStepJoined => 'Joined';

  @override
  String get connectCancelled =>
      'Cancelled. Scan or paste an invite when you\'re ready.';

  @override
  String inviteExpired(String ago) {
    return 'This invite expired $ago ago. Ask the host for a new one.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'The relay $relay refused the connection. Make sure it is running and try again.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'Can\'t reach $relay. Check your internet connection and try again.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay did not respond in time. Try again in a moment.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Still trying to reach $relay. Check that it is online and your network is up.';
  }

  @override
  String get connectErrorSessionExpired =>
      'This room has expired. Ask the host for a new invite.';

  @override
  String get connectErrorSessionNotFound =>
      'This room doesn\'t exist anymore. Ask the host for a new invite.';

  @override
  String get connectErrorHostOffline =>
      'The room\'s host computer is offline. Ask the room owner to start OpenClaw, then try again.';

  @override
  String get connectErrorSessionInUse =>
      'This room is already open in another app. Close it there, then try again.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay did not confirm the room in time. Try again in a moment.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'The room host did not answer. Ask the room owner to check that OpenClaw is running, then try again.';

  @override
  String get connectErrorInvalidKey =>
      'The invite key doesn\'t match this room. Ask the host for a new invite.';

  @override
  String get connectErrorRateLimited =>
      'Too many attempts. Wait a minute before trying again.';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get notificationExplainerTitle => 'Get notified about replies';

  @override
  String get notificationExplainerBody =>
      'Hearth Room can notify you when your assistant or someone in the room replies while the app is in the background. The system will ask for permission next; you can also skip it for now.';

  @override
  String get notificationExplainerEnable => 'Enable notifications';

  @override
  String get notificationExplainerLater => 'Not now';

  @override
  String get sendTooltip => 'Send';

  @override
  String sendFailed(String error) {
    return 'Send failed: $error';
  }

  @override
  String get sessionDisconnected =>
      'Session disconnected. Scan again to start a new PrivateClaw session.';

  @override
  String get scanSheetTitle => 'Scan a PrivateClaw invite QR code';

  @override
  String get scanSheetHint =>
      'If scanning is unavailable in the simulator, paste the invite link instead.';

  @override
  String get scanSheetPickPhoto => 'Scan from photo';

  @override
  String get scanSheetPickPhotoLoading => 'Reading photo…';

  @override
  String get scanSheetNoQrInPhoto =>
      'No QR code was found in the selected photo.';

  @override
  String get scanSheetPhotoUnsupported =>
      'This device cannot read QR codes from saved photos yet. Paste the invite link instead.';

  @override
  String get scanSheetPhotoFailed => 'Couldn\'t read the selected photo.';

  @override
  String get scannerPermissionDenied =>
      'Camera access is required for live QR scanning. You can also choose a photo instead.';

  @override
  String get scannerUnsupported =>
      'Live camera scanning is unavailable here. Choose a photo instead, or paste the invite link.';

  @override
  String get scannerUnavailable =>
      'QR scanning is temporarily unavailable. Choose a photo instead, or paste the invite link.';

  @override
  String get scannerLoading => 'Starting camera…';

  @override
  String get relayConnecting => 'Connecting to the relay…';

  @override
  String get relayHandshake =>
      'Relay connected. Finishing the encrypted handshake…';

  @override
  String relayConnectionError(String details) {
    return 'Connection error: $details';
  }

  @override
  String get relaySessionClosed => 'Session closed.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Session closed: $reason';
  }

  @override
  String relayError(String details) {
    return 'Relay error: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Received an unknown relay event: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Received an unknown encrypted message type: $payloadType';
  }

  @override
  String get nonDefaultRelayWarningTitle => 'Custom relay server';

  @override
  String nonDefaultRelayWarningBody(String relayLabel) {
    return 'This invite points to $relayLabel instead of the default PrivateClaw relay. Continue only if you trust this server.';
  }

  @override
  String get relayWarningCancelButton => 'Cancel';

  @override
  String get relayWarningContinueButton => 'Continue';

  @override
  String get sessionQrTitle => 'Current session QR';

  @override
  String get sessionQrHint =>
      'Share this QR in person before the session expires.';

  @override
  String get copyInviteLinkButton => 'Copy invite link';

  @override
  String get inviteLinkCopied => 'Invite link copied.';

  @override
  String get welcomeFallback => 'PrivateClaw connected.';

  @override
  String sessionRenewedNotice(String expiresAt, String remaining) {
    return 'Session renewed. New expiry: $expiresAt ($remaining left).';
  }

  @override
  String get sessionRenewPromptTitle => 'Session expiring soon';

  @override
  String sessionRenewPromptBody(String remaining) {
    return 'This session expires in $remaining. Any member can renew it now.';
  }

  @override
  String get sessionRenewButton => 'Renew session';

  @override
  String get sessionRenewButtonPending => 'Renewing…';

  @override
  String groupChatSummary(int count) {
    return 'Group chat • $count participants';
  }

  @override
  String get groupModeLabel => 'Mode: group chat';

  @override
  String currentAppLabel(String label) {
    return 'This app: $label';
  }

  @override
  String get preparingAudioAttachment => 'Preparing audio…';

  @override
  String get preparingVideoAttachment => 'Preparing video…';

  @override
  String get switchToVoiceInputTooltip => 'Voice input';

  @override
  String get switchToTextInputTooltip => 'Keyboard input';

  @override
  String get voiceRecordHoldToSend => 'Hold to Talk';

  @override
  String get voiceRecordTapToStart => 'Tap to start recording';

  @override
  String get voiceRecordTapAgainToSend => 'Tap again to send';

  @override
  String get voiceRecordReleaseToSend => 'Release to send';

  @override
  String get voiceRecordSending => 'Sending voice message…';

  @override
  String get voiceRecordUnavailable =>
      'Wait for the session to finish connecting…';

  @override
  String get voiceRecordingPermissionDenied =>
      'Microphone access is required for voice messages.';

  @override
  String get voiceRecordingUnsupported =>
      'Voice recording is unavailable on this device.';

  @override
  String get voiceRecordingTooShort =>
      'Record a little longer before sending your voice message.';

  @override
  String get voiceRecordingTooLarge =>
      'This voice message is too large to send inline.';

  @override
  String get voiceRecordingCancelled => 'Voice recording cancelled.';

  @override
  String voiceRecordingFailed(String error) {
    return 'Voice recording failed: $error';
  }

  @override
  String get emojiPickerTooltip => 'Emoji';

  @override
  String get emojiPickerTitle => 'Common emoji';

  @override
  String get sendShortcutHintMac => '⌘⏎ to send';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ to send';

  @override
  String get composerExpandTooltip => 'Expand editor';

  @override
  String get composerFullscreenTitle => 'Expanded composer';

  @override
  String get emojiPickerFrequentTab => 'Frequent';

  @override
  String get emojiPickerDefaultTab => 'Default';

  @override
  String get photoTrayTooltip => 'Photos';

  @override
  String get photoTrayCameraButton => 'Camera';

  @override
  String get photoTrayGalleryButton => 'Gallery';

  @override
  String get photoTrayNoImages => 'No photos available.';

  @override
  String get photoTrayAndroidRecentPhotosUnavailable =>
      'Recent photo browsing is turned off on Android in this build. Use Camera or Gallery instead.';

  @override
  String get photoLibraryPermissionDenied =>
      'Photo access is required to browse recent images.';

  @override
  String get filePickerTooltip => 'Files';

  @override
  String attachmentOpenFailed(String name) {
    return 'Couldn\'t open $name.';
  }

  @override
  String get assistantMessageAiGeneratedLabel => 'AI-generated';

  @override
  String get assistantMessageReportInappropriateContent =>
      'Report inappropriate content';

  @override
  String get voiceRecordingSlideUpToCancel =>
      'Release to send · slide up to cancel';

  @override
  String get voiceRecordingReleaseToCancel => 'Release to cancel';
}
