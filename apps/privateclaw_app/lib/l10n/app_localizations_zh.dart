// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => '断开连接';

  @override
  String get disconnectConfirmTitle => '离开这个房间？';

  @override
  String get disconnectConfirmBody => '返回需要新的邀请，本设备上的消息将被清除。';

  @override
  String get entryTitle => '一次性私有会话入口';

  @override
  String get inviteInputLabel => '邀请链接或二维码内容';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => '扫描二维码';

  @override
  String get connectSessionButton => '连接会话';

  @override
  String get showSessionQrButton => '显示当前二维码';

  @override
  String get savedSessionsButton => '历史会话';

  @override
  String get savedSessionsTitle => '历史会话';

  @override
  String get savedSessionsEmpty => '暂时还没有可切换的历史会话。';

  @override
  String get sessionSectionRoom => '房间';

  @override
  String get sessionSectionMembers => '成员';

  @override
  String get sessionSectionActions => '操作';

  @override
  String get sessionLabel => '会话';

  @override
  String get expiresLabel => '过期时间';

  @override
  String get initialStatus => '扫描 PrivateClaw 二维码或粘贴邀请链接，开始一次性会话。';

  @override
  String get enterValidInvite => '请输入或扫描有效的 PrivateClaw 邀请链接。';

  @override
  String get connectingRelay => '正在连接 PrivateClaw 中继服务…';

  @override
  String connectFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get encryptedChatPlaceholder => '会话连接成功后，这里会显示端到端加密的聊天记录。';

  @override
  String get emptyStateTitle => '扫描你的第一个邀请';

  @override
  String get emptyStateBody =>
      '房间由电脑上的 PrivateClaw 创建。在那里运行 /privateclaw，扫描它显示的一次性二维码，或把邀请链接粘贴到上方。';

  @override
  String get getPrivateClawButton => '获取电脑版 PrivateClaw';

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingGetStarted => '开始使用';

  @override
  String onboardingStepLabel(String current, String total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get onboardingPage1Title => '与你自己的助手私密聊天';

  @override
  String get onboardingPage1Body =>
      'Hearth Room 是 PrivateClaw 的 Mac 客户端。它加入的是托管在你自己电脑上的房间，消息只会发给你自己掌控的助手。';

  @override
  String get onboardingPage2Title => '用一次性邀请加入';

  @override
  String get onboardingPage2Body =>
      '电脑上免费的 PrivateClaw 桌面端会创建房间并显示二维码。用摄像头扫描，或粘贴邀请链接即可。';

  @override
  String get onboardingPage3Title => '无需账号，端到端加密。';

  @override
  String get onboardingPage3Body => '消息在你的 Mac 上加密，只有房间主机才能解密阅读，中继只负责转发密文。';

  @override
  String get onboardingPointNoAccount => '无需账号，无需注册';

  @override
  String get onboardingPointEncrypted => '中继只能看到密文';

  @override
  String get onboardingPointOpenSource => '开源，可自行审计';

  @override
  String get onboardingReplay => '再看一遍介绍';

  @override
  String get menuEditTitle => '编辑';

  @override
  String get menuWindowTitle => '窗口';

  @override
  String get menuHelpTitle => '帮助';

  @override
  String get menuUndo => '撤销';

  @override
  String get menuRedo => '重做';

  @override
  String get sendHintActive => '发送加密消息…';

  @override
  String get sendHintInactive => '等待会话完成连接…';

  @override
  String get sendHintIdle => '加入房间后即可开始聊天…';

  @override
  String get connectStepRelay => '中继';

  @override
  String get connectStepHandshake => '握手';

  @override
  String get connectStepJoined => '已加入';

  @override
  String get connectCancelled => '已取消。准备好后扫描或粘贴邀请即可。';

  @override
  String inviteExpired(String ago) {
    return '这个邀请已在 $ago 前过期。请向房主要一个新的。';
  }

  @override
  String connectErrorRefused(String relay) {
    return '中继 $relay 拒绝了连接。请确认它正在运行后重试。';
  }

  @override
  String connectErrorNetwork(String relay) {
    return '无法连接到 $relay。请检查网络后重试。';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay 未及时响应。请稍后重试。';
  }

  @override
  String connectStillTrying(String relay) {
    return '仍在尝试连接 $relay。请确认它在线且网络正常。';
  }

  @override
  String get connectErrorSessionExpired => '这个房间已过期。请向房主要一个新邀请。';

  @override
  String get connectErrorSessionNotFound => '这个房间已不存在。请向房主要一个新邀请。';

  @override
  String get connectErrorHostOffline => '房间所在的电脑不在线。请让房主启动 OpenClaw 后再试。';

  @override
  String get connectErrorSessionInUse => '这个房间已在另一个 App 中打开。请先在那里关闭后再试。';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay 未及时确认房间。请稍后重试。';
  }

  @override
  String get connectErrorHandshakeTimeout => '房主没有响应。请让房主确认 OpenClaw 正在运行后再试。';

  @override
  String get connectErrorInvalidKey => '邀请密钥与这个房间不匹配。请向房主要一个新邀请。';

  @override
  String get connectErrorRateLimited => '尝试次数过多。请稍等一分钟再试。';

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String get notificationExplainerTitle => '开启回复通知';

  @override
  String get notificationExplainerBody =>
      '应用在后台时，如果助手或房间里的成员回复了，Hearth Room 可以通知你。系统接下来会请求权限；你也可以暂时跳过。';

  @override
  String get notificationExplainerEnable => '开启通知';

  @override
  String get notificationExplainerLater => '暂不';

  @override
  String get sendTooltip => '发送';

  @override
  String sendFailed(String error) {
    return '发送失败：$error';
  }

  @override
  String get sessionDisconnected => '会话已断开，请重新扫码以开始新的 PrivateClaw 会话。';

  @override
  String get scanSheetTitle => '扫描 PrivateClaw 邀请二维码';

  @override
  String get scanSheetHint => '如果模拟器无法扫码，也可以直接粘贴邀请链接。';

  @override
  String get scanSheetPickPhoto => '识别本地图片';

  @override
  String get scanSheetPickPhotoLoading => '正在识别图片…';

  @override
  String get scanSheetNoQrInPhoto => '所选图片中没有识别到二维码。';

  @override
  String get scanSheetPhotoUnsupported => '当前设备暂不支持从本地图片识别二维码，请直接粘贴邀请链接。';

  @override
  String get scanSheetPhotoFailed => '无法读取所选图片。';

  @override
  String get scannerPermissionDenied => '实时扫码需要相机权限。你也可以改为选择本地图片识别。';

  @override
  String get scannerUnsupported => '当前设备无法使用实时相机扫码。你可以改为选择本地图片，或直接粘贴邀请链接。';

  @override
  String get scannerUnavailable => '扫码暂时不可用。你可以改为选择本地图片，或直接粘贴邀请链接。';

  @override
  String get scannerLoading => '正在启动摄像头…';

  @override
  String get relayConnecting => '正在连接中继服务…';

  @override
  String get relayHandshake => '已连接中继服务，正在完成加密握手…';

  @override
  String relayConnectionError(String details) {
    return '连接错误：$details';
  }

  @override
  String get relaySessionClosed => '会话已关闭。';

  @override
  String relaySessionClosedWithReason(String reason) {
    return '会话已关闭：$reason';
  }

  @override
  String relayError(String details) {
    return '中继错误：$details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return '收到未知中继事件：$eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return '收到未知加密消息类型：$payloadType';
  }

  @override
  String get nonDefaultRelayWarningTitle => '自定义 relay 服务器';

  @override
  String nonDefaultRelayWarningBody(String relayLabel) {
    return '这个邀请使用的是 $relayLabel，而不是默认的 PrivateClaw relay。只有在你信任这台服务器时才继续。';
  }

  @override
  String get relayWarningCancelButton => '取消';

  @override
  String get relayWarningContinueButton => '继续';

  @override
  String get sessionQrTitle => '当前会话二维码';

  @override
  String get sessionQrHint => '请在会话过期前当面分享这个二维码。';

  @override
  String get copyInviteLinkButton => '复制邀请链接';

  @override
  String get inviteLinkCopied => '邀请链接已复制。';

  @override
  String get welcomeFallback => 'PrivateClaw 已连接。';

  @override
  String sessionRenewedNotice(String expiresAt, String remaining) {
    return '会话已续期。新的过期时间：$expiresAt（剩余 $remaining）。';
  }

  @override
  String get sessionRenewPromptTitle => '会话即将过期';

  @override
  String sessionRenewPromptBody(String remaining) {
    return '这个会话将在 $remaining 后过期。任意成员现在都可以点按钮自动发送续期命令。';
  }

  @override
  String get sessionRenewButton => '续期会话';

  @override
  String get sessionRenewButtonPending => '正在续期…';

  @override
  String groupChatSummary(int count) {
    return '群聊 • $count 位参与者';
  }

  @override
  String get groupModeLabel => '模式：群聊';

  @override
  String currentAppLabel(String label) {
    return '当前应用：$label';
  }

  @override
  String get preparingAudioAttachment => '正在准备音频…';

  @override
  String get preparingVideoAttachment => '正在准备视频…';

  @override
  String get switchToVoiceInputTooltip => '语音输入';

  @override
  String get switchToTextInputTooltip => '键盘输入';

  @override
  String get voiceRecordHoldToSend => '按住说话';

  @override
  String get voiceRecordTapToStart => '点击开始录音';

  @override
  String get voiceRecordTapAgainToSend => '再次点击发送语音';

  @override
  String get voiceRecordReleaseToSend => '松开发送语音';

  @override
  String get voiceRecordSending => '正在发送语音…';

  @override
  String get voiceRecordUnavailable => '等待会话完成连接后再录音…';

  @override
  String get voiceRecordingPermissionDenied => '发送语音消息需要麦克风权限。';

  @override
  String get voiceRecordingUnsupported => '当前设备暂不支持语音录制。';

  @override
  String get voiceRecordingTooShort => '请再多录一会儿再发送语音。';

  @override
  String get voiceRecordingTooLarge => '这条语音太大，无法直接发送。';

  @override
  String get voiceRecordingCancelled => '已取消语音录制。';

  @override
  String voiceRecordingFailed(String error) {
    return '语音录制失败：$error';
  }

  @override
  String get emojiPickerTooltip => '表情';

  @override
  String get emojiPickerTitle => '常用表情';

  @override
  String get sendShortcutHintMac => '⌘⏎ 发送';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ 发送';

  @override
  String get composerExpandTooltip => '展开编辑';

  @override
  String get composerFullscreenTitle => '全屏编辑';

  @override
  String get emojiPickerFrequentTab => '常用';

  @override
  String get emojiPickerDefaultTab => '默认';

  @override
  String get photoTrayTooltip => '照片';

  @override
  String get photoTrayCameraButton => '拍照';

  @override
  String get photoTrayGalleryButton => '图库';

  @override
  String get photoTrayNoImages => '暂无照片';

  @override
  String get photoTrayAndroidRecentPhotosUnavailable =>
      '这个 Android 版本不会直接浏览最近照片；请改用“拍照”或“图库”。';

  @override
  String get photoLibraryPermissionDenied => '需要允许访问照片，才能浏览最近图片。';

  @override
  String get filePickerTooltip => '文件';

  @override
  String attachmentOpenFailed(String name) {
    return '无法打开 $name。';
  }

  @override
  String get assistantMessageAiGeneratedLabel => 'AI生成';

  @override
  String get assistantMessageReportInappropriateContent => '报告不合适内容';

  @override
  String get voiceRecordingSlideUpToCancel => '松开发送，上滑取消';

  @override
  String get voiceRecordingReleaseToCancel => '松开取消发送';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => '中斷連線';

  @override
  String get disconnectConfirmTitle => '離開這個房間？';

  @override
  String get disconnectConfirmBody => '返回需要新的邀請，此裝置上的訊息將被清除。';

  @override
  String get entryTitle => '一次性私密會話入口';

  @override
  String get inviteInputLabel => '邀請連結或 QR 內容';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => '掃描 QR Code';

  @override
  String get connectSessionButton => '連接會話';

  @override
  String get showSessionQrButton => '顯示目前 QR Code';

  @override
  String get savedSessionsButton => '歷史會話';

  @override
  String get savedSessionsTitle => '歷史會話';

  @override
  String get savedSessionsEmpty => '暫時還沒有可切換的歷史會話。';

  @override
  String get sessionSectionRoom => '房間';

  @override
  String get sessionSectionMembers => '成員';

  @override
  String get sessionSectionActions => '操作';

  @override
  String get sessionLabel => '會話';

  @override
  String get expiresLabel => '到期時間';

  @override
  String get initialStatus => '掃描 PrivateClaw QR Code 或貼上邀請連結，即可開始一次性會話。';

  @override
  String get enterValidInvite => '請貼上或掃描有效的 PrivateClaw 邀請連結。';

  @override
  String get connectingRelay => '正在連接 PrivateClaw 中繼服務…';

  @override
  String connectFailed(String error) {
    return '連線失敗：$error';
  }

  @override
  String get encryptedChatPlaceholder => '會話連線成功後，這裡會顯示端對端加密的聊天內容。';

  @override
  String get emptyStateTitle => '掃描你的第一個邀請';

  @override
  String get emptyStateBody =>
      '房間由電腦上的 PrivateClaw 建立。在那裡執行 /privateclaw，掃描它顯示的一次性 QR 碼，或把邀請連結貼到上方。';

  @override
  String get getPrivateClawButton => '取得電腦版 PrivateClaw';

  @override
  String get onboardingSkip => '略過';

  @override
  String get onboardingContinue => '繼續';

  @override
  String get onboardingGetStarted => '開始使用';

  @override
  String onboardingStepLabel(String current, String total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get onboardingPage1Title => '與你自己的助理私密聊天';

  @override
  String get onboardingPage1Body =>
      'Hearth Room 是 PrivateClaw 的 Mac 用戶端。它加入的是託管在你自己電腦上的房間，訊息只會傳給你自己掌控的助理。';

  @override
  String get onboardingPage2Title => '用一次性邀請加入';

  @override
  String get onboardingPage2Body =>
      '電腦上免費的 PrivateClaw 桌面版會建立房間並顯示 QR 碼。用相機掃描，或貼上邀請連結即可。';

  @override
  String get onboardingPage3Title => '無需帳號，端對端加密。';

  @override
  String get onboardingPage3Body => '訊息在你的 Mac 上加密，只有房間主機才能解密閱讀，中繼只負責轉發密文。';

  @override
  String get onboardingPointNoAccount => '無需帳號，無需註冊';

  @override
  String get onboardingPointEncrypted => '中繼只能看到密文';

  @override
  String get onboardingPointOpenSource => '開源，可自行稽核';

  @override
  String get onboardingReplay => '再看一次介紹';

  @override
  String get menuEditTitle => '編輯';

  @override
  String get menuWindowTitle => '視窗';

  @override
  String get menuHelpTitle => '說明';

  @override
  String get menuUndo => '復原';

  @override
  String get menuRedo => '重做';

  @override
  String get sendHintActive => '傳送加密訊息…';

  @override
  String get sendHintInactive => '等待會話完成連線…';

  @override
  String get sendHintIdle => '加入房間後即可開始聊天…';

  @override
  String get connectStepRelay => '中繼';

  @override
  String get connectStepHandshake => '交握';

  @override
  String get connectStepJoined => '已加入';

  @override
  String get connectCancelled => '已取消。準備好後掃描或貼上邀請即可。';

  @override
  String inviteExpired(String ago) {
    return '這個邀請已在 $ago 前過期。請向房主要一個新的。';
  }

  @override
  String connectErrorRefused(String relay) {
    return '中繼 $relay 拒絕了連線。請確認它正在執行後重試。';
  }

  @override
  String connectErrorNetwork(String relay) {
    return '無法連線到 $relay。請檢查網路後重試。';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay 未及時回應。請稍後重試。';
  }

  @override
  String connectStillTrying(String relay) {
    return '仍在嘗試連線 $relay。請確認它在線且網路正常。';
  }

  @override
  String get connectErrorSessionExpired => '這個房間已過期。請向房主要一個新邀請。';

  @override
  String get connectErrorSessionNotFound => '這個房間已不存在。請向房主要一個新邀請。';

  @override
  String get connectErrorHostOffline => '房間所在的電腦不在線上。請讓房主啟動 OpenClaw 後再試。';

  @override
  String get connectErrorSessionInUse => '這個房間已在另一個 App 中開啟。請先在那裡關閉後再試。';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay 未及時確認房間。請稍後重試。';
  }

  @override
  String get connectErrorHandshakeTimeout => '房主沒有回應。請讓房主確認 OpenClaw 正在執行後再試。';

  @override
  String get connectErrorInvalidKey => '邀請金鑰與這個房間不符。請向房主要一個新邀請。';

  @override
  String get connectErrorRateLimited => '嘗試次數過多。請稍等一分鐘再試。';

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String get notificationExplainerTitle => '開啟回覆通知';

  @override
  String get notificationExplainerBody =>
      '應用在背景時，如果助手或房間裡的成員回覆了，Hearth Room 可以通知你。系統接下來會請求權限；你也可以暫時跳過。';

  @override
  String get notificationExplainerEnable => '開啟通知';

  @override
  String get notificationExplainerLater => '暫不';

  @override
  String get sendTooltip => '傳送';

  @override
  String sendFailed(String error) {
    return '傳送失敗：$error';
  }

  @override
  String get sessionDisconnected => '會話已中斷，請重新掃碼開始新的 PrivateClaw 會話。';

  @override
  String get scanSheetTitle => '掃描 PrivateClaw 邀請 QR Code';

  @override
  String get scanSheetHint => '如果模擬器無法掃碼，也可以直接貼上邀請連結。';

  @override
  String get scanSheetPickPhoto => '辨識本機圖片';

  @override
  String get scanSheetPickPhotoLoading => '正在辨識圖片…';

  @override
  String get scanSheetNoQrInPhoto => '所選圖片中沒有偵測到 QR Code。';

  @override
  String get scanSheetPhotoUnsupported => '此裝置暫不支援從本機圖片辨識 QR Code，請直接貼上邀請連結。';

  @override
  String get scanSheetPhotoFailed => '無法讀取所選圖片。';

  @override
  String get scannerPermissionDenied => '即時掃碼需要相機權限。你也可以改為選擇本機圖片辨識。';

  @override
  String get scannerUnsupported => '此裝置無法使用即時相機掃碼。你可以改為選擇本機圖片，或直接貼上邀請連結。';

  @override
  String get scannerUnavailable => '掃碼功能暫時不可用。你可以改為選擇本機圖片，或直接貼上邀請連結。';

  @override
  String get scannerLoading => '正在啟動相機…';

  @override
  String get relayConnecting => '正在連接中繼服務…';

  @override
  String get relayHandshake => '已連接中繼服務，正在完成加密握手…';

  @override
  String relayConnectionError(String details) {
    return '連線錯誤：$details';
  }

  @override
  String get relaySessionClosed => '會話已關閉。';

  @override
  String relaySessionClosedWithReason(String reason) {
    return '會話已關閉：$reason';
  }

  @override
  String relayError(String details) {
    return '中繼錯誤：$details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return '收到未知的中繼事件：$eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return '收到未知的加密訊息類型：$payloadType';
  }

  @override
  String get sessionQrTitle => '目前工作階段 QR Code';

  @override
  String get sessionQrHint => '請在工作階段到期前當面分享這個 QR Code。';

  @override
  String get copyInviteLinkButton => '複製邀請連結';

  @override
  String get inviteLinkCopied => '邀請連結已複製。';

  @override
  String get welcomeFallback => 'PrivateClaw 已連線。';

  @override
  String sessionRenewedNotice(String expiresAt, String remaining) {
    return '工作階段已續期。新的到期時間：$expiresAt（剩餘 $remaining）。';
  }

  @override
  String get sessionRenewPromptTitle => '工作階段即將到期';

  @override
  String sessionRenewPromptBody(String remaining) {
    return '這個工作階段將在 $remaining 後到期。任何成員現在都可以點按按鈕自動送出續期指令。';
  }

  @override
  String get sessionRenewButton => '續期工作階段';

  @override
  String get sessionRenewButtonPending => '續期中…';

  @override
  String groupChatSummary(int count) {
    return '群聊 • $count 位參與者';
  }

  @override
  String get groupModeLabel => '模式：群聊';

  @override
  String currentAppLabel(String label) {
    return '目前應用程式：$label';
  }

  @override
  String get preparingAudioAttachment => '正在準備音訊…';

  @override
  String get preparingVideoAttachment => '正在準備影片…';

  @override
  String get switchToVoiceInputTooltip => '語音輸入';

  @override
  String get switchToTextInputTooltip => '鍵盤輸入';

  @override
  String get voiceRecordHoldToSend => '按住說話';

  @override
  String get voiceRecordReleaseToSend => '放開立即傳送語音';

  @override
  String get voiceRecordSending => '正在傳送語音…';

  @override
  String get voiceRecordUnavailable => '請等待會話完成連線後再錄音…';

  @override
  String get voiceRecordingPermissionDenied => '傳送語音訊息需要麥克風權限。';

  @override
  String get voiceRecordingUnsupported => '此裝置暫不支援語音錄製。';

  @override
  String get voiceRecordingTooShort => '請再多按住一會兒再放開傳送。';

  @override
  String get voiceRecordingTooLarge => '這段語音太大，無法直接傳送。';

  @override
  String get voiceRecordingCancelled => '已取消語音錄製。';

  @override
  String voiceRecordingFailed(String error) {
    return '語音錄製失敗：$error';
  }

  @override
  String get emojiPickerTooltip => '表情';

  @override
  String get emojiPickerTitle => '常用表情';

  @override
  String get sendShortcutHintMac => '⌘⏎ 傳送';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ 傳送';

  @override
  String get composerExpandTooltip => '展開編輯';

  @override
  String get composerFullscreenTitle => '全螢幕編輯';

  @override
  String get emojiPickerFrequentTab => '常用';

  @override
  String get emojiPickerDefaultTab => '預設';

  @override
  String get photoTrayTooltip => '照片';

  @override
  String get photoTrayCameraButton => '拍照';

  @override
  String get photoTrayGalleryButton => '圖庫';

  @override
  String get photoTrayNoImages => '暫無照片';

  @override
  String get photoLibraryPermissionDenied => '需要允許存取照片，才能瀏覽最近圖片。';

  @override
  String get filePickerTooltip => '檔案';

  @override
  String attachmentOpenFailed(String name) {
    return '無法打開 $name。';
  }

  @override
  String get assistantMessageAiGeneratedLabel => 'AI生成';

  @override
  String get assistantMessageReportInappropriateContent => '報告不合適內容';

  @override
  String get voiceRecordingSlideUpToCancel => '鬆開傳送，上滑取消';

  @override
  String get voiceRecordingReleaseToCancel => '鬆開取消傳送';
}
