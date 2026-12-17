// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => '切断';

  @override
  String get disconnectConfirmTitle => 'この部屋を退出しますか？';

  @override
  String get disconnectConfirmBody => '戻るには新しい招待が必要で、この端末のメッセージは消去されます。';

  @override
  String get entryTitle => 'ワンタイムのプライベートセッション';

  @override
  String get inviteInputLabel => '招待リンクまたは QR ペイロード';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'QR コードをスキャン';

  @override
  String get connectSessionButton => 'セッションに接続';

  @override
  String get showSessionQrButton => 'Show current QR';

  @override
  String get savedSessionsButton => 'Saved sessions';

  @override
  String get savedSessionsTitle => 'Saved sessions';

  @override
  String get savedSessionsEmpty => 'No saved sessions yet.';

  @override
  String get sessionSectionRoom => '部屋';

  @override
  String get sessionSectionMembers => 'メンバー';

  @override
  String get sessionSectionActions => '操作';

  @override
  String get sessionLabel => 'セッション';

  @override
  String get expiresLabel => '有効期限';

  @override
  String get initialStatus =>
      'PrivateClaw の QR コードをスキャンするか招待リンクを貼り付けて、ワンタイムセッションを開始します。';

  @override
  String get enterValidInvite => '有効な PrivateClaw 招待リンクを貼り付けるかスキャンしてください。';

  @override
  String get connectingRelay => 'PrivateClaw リレーに接続しています…';

  @override
  String connectFailed(String error) {
    return '接続に失敗しました: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'セッションの接続が完了すると、エンドツーエンドで暗号化されたチャットがここに表示されます。';

  @override
  String get emptyStateTitle => '最初の招待をスキャンしよう';

  @override
  String get emptyStateBody =>
      '部屋はコンピューター上の PrivateClaw で作成します。そこで /privateclaw を実行し、表示されるワンタイム QR コードをスキャンするか、上に招待リンクを貼り付けてください。';

  @override
  String get getPrivateClawButton => 'デスクトップ版 PrivateClaw を入手';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingContinue => '次へ';

  @override
  String get onboardingGetStarted => '始める';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'ステップ $current / $total';
  }

  @override
  String get onboardingPage1Title => '自分専用のアシスタントと、プライベートにチャット';

  @override
  String get onboardingPage1Body =>
      'Hearth Room は PrivateClaw の Mac クライアントです。あなたのコンピュータ上でホストされるルームに参加するため、メッセージは自分で管理するアシスタントに届きます。';

  @override
  String get onboardingPage2Title => '使い切りの招待で参加';

  @override
  String get onboardingPage2Body =>
      'コンピュータ上の無料 PrivateClaw デスクトップアプリがルームを作成し、QR コードを表示します。カメラでスキャンするか、招待リンクを貼り付けてください。';

  @override
  String get onboardingPage3Title => 'アカウント不要。エンドツーエンドで暗号化。';

  @override
  String get onboardingPage3Body =>
      'メッセージは Mac 上で暗号化され、ルームのホストだけが読めます。リレーは暗号文を転送するだけです。';

  @override
  String get onboardingPointNoAccount => 'アカウント登録は不要';

  @override
  String get onboardingPointEncrypted => 'リレーには暗号文しか見えない';

  @override
  String get onboardingPointOpenSource => 'オープンソースなので自分で監査できる';

  @override
  String get onboardingReplay => '紹介をもう一度見る';

  @override
  String get menuEditTitle => '編集';

  @override
  String get menuWindowTitle => 'ウィンドウ';

  @override
  String get menuHelpTitle => 'ヘルプ';

  @override
  String get menuUndo => '取り消す';

  @override
  String get menuRedo => 'やり直す';

  @override
  String get sendHintActive => '暗号化メッセージを送信…';

  @override
  String get sendHintInactive => 'セッション接続の完了を待っています…';

  @override
  String get sendHintIdle => '部屋に参加するとチャットを始められます…';

  @override
  String get connectStepRelay => 'リレー';

  @override
  String get connectStepHandshake => 'ハンドシェイク';

  @override
  String get connectStepJoined => '参加済み';

  @override
  String get connectCancelled => 'キャンセルしました。準備ができたら招待をスキャンするか貼り付けてください。';

  @override
  String inviteExpired(String ago) {
    return 'この招待は $ago 前に期限切れになりました。ホストに新しい招待を頼んでください。';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'リレー $relay が接続を拒否しました。起動していることを確認して再試行してください。';
  }

  @override
  String connectErrorNetwork(String relay) {
    return '$relay に接続できません。インターネット接続を確認して再試行してください。';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay が時間内に応答しませんでした。しばらくしてから再試行してください。';
  }

  @override
  String connectStillTrying(String relay) {
    return '$relay への接続を再試行しています。リレーがオンラインで、ネットワークが有効か確認してください。';
  }

  @override
  String get connectErrorSessionExpired => 'この部屋は期限切れです。ホストに新しい招待を頼んでください。';

  @override
  String get connectErrorSessionNotFound => 'この部屋はもう存在しません。ホストに新しい招待を頼んでください。';

  @override
  String get connectErrorHostOffline =>
      'この部屋のホストのコンピュータがオフラインです。ホストに OpenClaw を起動してもらい、もう一度お試しください。';

  @override
  String get connectErrorSessionInUse =>
      'この部屋はすでに別のアプリで開いています。そちらで閉じてから、もう一度お試しください。';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay が時間内に部屋を確認しませんでした。しばらくしてからもう一度お試しください。';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      '部屋のホストから応答がありません。ホストに OpenClaw が起動していることを確認してもらい、もう一度お試しください。';

  @override
  String get connectErrorInvalidKey => '招待キーがこの部屋と一致しません。ホストに新しい招待を頼んでください。';

  @override
  String get connectErrorRateLimited => '試行回数が多すぎます。しばらく待ってから再試行してください。';

  @override
  String get dateToday => '今日';

  @override
  String get dateYesterday => '昨日';

  @override
  String get notificationExplainerTitle => '返信を通知で受け取る';

  @override
  String get notificationExplainerBody =>
      'アプリがバックグラウンドの間にアシスタントや部屋のメンバーが返信すると、Hearth Room が通知できます。次にシステムが許可を求めます。今はスキップすることもできます。';

  @override
  String get notificationExplainerEnable => '通知を有効にする';

  @override
  String get notificationExplainerLater => '今はしない';

  @override
  String get sendTooltip => '送信';

  @override
  String sendFailed(String error) {
    return '送信に失敗しました: $error';
  }

  @override
  String get sessionDisconnected =>
      'セッションが切断されました。新しい PrivateClaw セッションを開始するには再度スキャンしてください。';

  @override
  String get scanSheetTitle => 'PrivateClaw 招待 QR コードをスキャン';

  @override
  String get scanSheetHint => 'シミュレータでスキャンできない場合は、代わりに招待リンクを貼り付けてください。';

  @override
  String get scanSheetPickPhoto => '写真から読み取る';

  @override
  String get scanSheetPickPhotoLoading => '写真を読み取り中…';

  @override
  String get scanSheetNoQrInPhoto => '選択した写真に QR コードが見つかりませんでした。';

  @override
  String get scanSheetPhotoUnsupported =>
      'この端末では保存済み写真から QR コードを読み取れません。招待リンクを貼り付けてください。';

  @override
  String get scanSheetPhotoFailed => '選択した写真を読み取れませんでした。';

  @override
  String get scannerPermissionDenied =>
      'ライブ QR スキャンにはカメラ権限が必要です。代わりに写真を選んで読み取ることもできます。';

  @override
  String get scannerUnsupported =>
      'この環境ではライブカメラスキャンを利用できません。写真を選ぶか、招待リンクを貼り付けてください。';

  @override
  String get scannerUnavailable => 'QR スキャンは現在利用できません。写真を選ぶか、招待リンクを貼り付けてください。';

  @override
  String get scannerLoading => 'カメラを起動しています…';

  @override
  String get relayConnecting => 'リレーに接続しています…';

  @override
  String get relayHandshake => 'リレーに接続しました。暗号化ハンドシェイクを完了しています…';

  @override
  String relayConnectionError(String details) {
    return '接続エラー: $details';
  }

  @override
  String get relaySessionClosed => 'セッションが終了しました。';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'セッションが終了しました: $reason';
  }

  @override
  String relayError(String details) {
    return 'リレーエラー: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return '不明なリレーイベントを受信しました: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return '不明な暗号化メッセージ種別を受信しました: $payloadType';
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
  String get welcomeFallback => 'PrivateClaw に接続しました。';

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
    return 'グループチャット • $count 人';
  }

  @override
  String get groupModeLabel => 'モード: グループチャット';

  @override
  String currentAppLabel(String label) {
    return 'このアプリ: $label';
  }

  @override
  String get preparingAudioAttachment => '音声を準備しています…';

  @override
  String get preparingVideoAttachment => '動画を準備しています…';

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
  String get sendShortcutHintMac => '⌘⏎ で送信';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ で送信';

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
