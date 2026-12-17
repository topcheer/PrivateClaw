// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Putuskan';

  @override
  String get disconnectConfirmTitle => 'Keluar dari ruang ini?';

  @override
  String get disconnectConfirmBody =>
      'Kamu memerlukan undangan baru untuk kembali, dan pesan di perangkat ini akan dihapus.';

  @override
  String get entryTitle => 'Sesi privat sekali pakai';

  @override
  String get inviteInputLabel => 'Tautan undangan atau payload QR';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Pindai kode QR';

  @override
  String get connectSessionButton => 'Gabung sesi';

  @override
  String get showSessionQrButton => 'Show current QR';

  @override
  String get savedSessionsButton => 'Saved sessions';

  @override
  String get savedSessionsTitle => 'Saved sessions';

  @override
  String get savedSessionsEmpty => 'No saved sessions yet.';

  @override
  String get sessionSectionRoom => 'Ruang';

  @override
  String get sessionSectionMembers => 'Anggota';

  @override
  String get sessionSectionActions => 'Tindakan';

  @override
  String get sessionLabel => 'Sesi';

  @override
  String get expiresLabel => 'Kedaluwarsa';

  @override
  String get initialStatus =>
      'Pindai kode QR PrivateClaw atau tempel tautan undangan untuk memulai sesi sekali pakai.';

  @override
  String get enterValidInvite =>
      'Tempel atau pindai tautan undangan PrivateClaw yang valid.';

  @override
  String get connectingRelay => 'Menghubungkan ke relay PrivateClaw…';

  @override
  String connectFailed(String error) {
    return 'Gagal terhubung: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'Chat terenkripsi end-to-end akan muncul di sini setelah sesi terhubung.';

  @override
  String get emptyStateTitle => 'Pindai undangan pertamamu';

  @override
  String get emptyStateBody =>
      'Ruang dibuat oleh PrivateClaw di komputermu. Jalankan /privateclaw di sana, lalu pindai kode QR sekali pakai yang ditampilkan, atau tempel tautan undangan di atas.';

  @override
  String get getPrivateClawButton => 'Dapatkan PrivateClaw untuk desktop';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingContinue => 'Lanjutkan';

  @override
  String get onboardingGetStarted => 'Mulai';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Langkah $current dari $total';
  }

  @override
  String get onboardingPage1Title => 'Chat pribadi dengan asisten Anda sendiri';

  @override
  String get onboardingPage1Body =>
      'Hearth Room adalah klien Mac untuk PrivateClaw. Aplikasi ini bergabung ke ruangan yang dihosting di komputer Anda sendiri, sehingga pesan Anda sampai ke asisten yang Anda kendalikan.';

  @override
  String get onboardingPage2Title => 'Gabung dengan undangan sekali pakai';

  @override
  String get onboardingPage2Body =>
      'Aplikasi desktop PrivateClaw gratis di komputer Anda membuat ruangan dan menampilkan kode QR. Pindai dengan kamera atau tempel tautan undangannya.';

  @override
  String get onboardingPage3Title => 'Tanpa akun. Terenkripsi ujung ke ujung.';

  @override
  String get onboardingPage3Body =>
      'Pesan dienkripsi di Mac Anda dan hanya host ruangan yang bisa membacanya. Relay hanya meneruskan teks tersandi.';

  @override
  String get onboardingPointNoAccount => 'Tanpa akun, tanpa pendaftaran';

  @override
  String get onboardingPointEncrypted => 'Relay hanya melihat teks tersandi';

  @override
  String get onboardingPointOpenSource =>
      'Sumber terbuka, bisa Anda audit sendiri';

  @override
  String get onboardingReplay => 'Tonton lagi pengenalan';

  @override
  String get menuEditTitle => 'Edit';

  @override
  String get menuWindowTitle => 'Jendela';

  @override
  String get menuHelpTitle => 'Bantuan';

  @override
  String get menuUndo => 'Urungkan';

  @override
  String get menuRedo => 'Ulangi';

  @override
  String get sendHintActive => 'Kirim pesan terenkripsi…';

  @override
  String get sendHintInactive => 'Tunggu sesi selesai terhubung…';

  @override
  String get sendHintIdle => 'Gabung ke ruang untuk mulai mengobrol…';

  @override
  String get connectStepRelay => 'Relay';

  @override
  String get connectStepHandshake => 'Handshake';

  @override
  String get connectStepJoined => 'Bergabung';

  @override
  String get connectCancelled =>
      'Dibatalkan. Pindai atau tempel undangan saat kamu siap.';

  @override
  String inviteExpired(String ago) {
    return 'Undangan ini kedaluwarsa $ago yang lalu. Minta yang baru ke pembuat ruang.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'Relay $relay menolak koneksi. Pastikan relay berjalan lalu coba lagi.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'Tidak dapat menjangkau $relay. Periksa koneksi internetmu lalu coba lagi.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay tidak merespons tepat waktu. Coba lagi sebentar lagi.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Masih mencoba menjangkau $relay. Pastikan relay online dan jaringanmu berjalan.';
  }

  @override
  String get connectErrorSessionExpired =>
      'Ruang ini sudah kedaluwarsa. Minta undangan baru ke pembuat ruang.';

  @override
  String get connectErrorSessionNotFound =>
      'Ruang ini sudah tidak ada. Minta undangan baru ke pembuat ruang.';

  @override
  String get connectErrorHostOffline =>
      'Komputer host ruang ini sedang offline. Minta pembuat ruang untuk menjalankan OpenClaw, lalu coba lagi.';

  @override
  String get connectErrorSessionInUse =>
      'Ruang ini sudah terbuka di aplikasi lain. Tutup di sana, lalu coba lagi.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay tidak mengonfirmasi ruang tepat waktu. Coba lagi sebentar lagi.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'Host ruang tidak merespons. Minta pembuat ruang memastikan OpenClaw sedang berjalan, lalu coba lagi.';

  @override
  String get connectErrorInvalidKey =>
      'Kunci undangan tidak cocok dengan ruang ini. Minta undangan baru ke pembuat ruang.';

  @override
  String get connectErrorRateLimited =>
      'Terlalu banyak percobaan. Tunggu sebentar sebelum mencoba lagi.';

  @override
  String get dateToday => 'Hari ini';

  @override
  String get dateYesterday => 'Kemarin';

  @override
  String get notificationExplainerTitle => 'Dapatkan notifikasi balasan';

  @override
  String get notificationExplainerBody =>
      'Hearth Room dapat memberi tahu kamu saat asisten atau anggota ruang lain membalas saat aplikasi di latar belakang. Sistem akan meminta izin selanjutnya; kamu juga bisa melewatinya untuk saat ini.';

  @override
  String get notificationExplainerEnable => 'Aktifkan notifikasi';

  @override
  String get notificationExplainerLater => 'Nanti saja';

  @override
  String get sendTooltip => 'Kirim';

  @override
  String sendFailed(String error) {
    return 'Gagal mengirim: $error';
  }

  @override
  String get sessionDisconnected =>
      'Sesi terputus. Pindai lagi untuk memulai sesi PrivateClaw baru.';

  @override
  String get scanSheetTitle => 'Pindai QR undangan PrivateClaw';

  @override
  String get scanSheetHint =>
      'Jika simulator tidak bisa memindai, tempel tautan undangan secara langsung.';

  @override
  String get scanSheetPickPhoto => 'Baca dari gambar';

  @override
  String get scanSheetPickPhotoLoading => 'Sedang membaca gambar…';

  @override
  String get scanSheetNoQrInPhoto =>
      'Tidak ada kode QR yang ditemukan pada gambar yang dipilih.';

  @override
  String get scanSheetPhotoUnsupported =>
      'Perangkat ini belum bisa membaca kode QR dari gambar tersimpan. Tempel tautan undangan.';

  @override
  String get scanSheetPhotoFailed => 'Gagal membaca gambar yang dipilih.';

  @override
  String get scannerPermissionDenied =>
      'Akses kamera diperlukan untuk pemindaian QR langsung. Anda juga bisa memilih gambar sebagai gantinya.';

  @override
  String get scannerUnsupported =>
      'Pemindaian kamera langsung tidak tersedia di sini. Pilih gambar atau tempel tautan undangan.';

  @override
  String get scannerUnavailable =>
      'Pemindaian QR sedang tidak tersedia. Pilih gambar atau tempel tautan undangan.';

  @override
  String get scannerLoading => 'Memulai kamera…';

  @override
  String get relayConnecting => 'Menghubungkan ke relay…';

  @override
  String get relayHandshake =>
      'Relay terhubung. Menyelesaikan handshake terenkripsi…';

  @override
  String relayConnectionError(String details) {
    return 'Kesalahan koneksi: $details';
  }

  @override
  String get relaySessionClosed => 'Sesi ditutup.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Sesi ditutup: $reason';
  }

  @override
  String relayError(String details) {
    return 'Kesalahan relay: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Menerima event relay yang tidak dikenal: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Menerima jenis pesan terenkripsi yang tidak dikenal: $payloadType';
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
  String get welcomeFallback => 'PrivateClaw terhubung.';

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
    return 'Obrolan grup • $count peserta';
  }

  @override
  String get groupModeLabel => 'Mode: obrolan grup';

  @override
  String currentAppLabel(String label) {
    return 'Aplikasi ini: $label';
  }

  @override
  String get preparingAudioAttachment => 'Menyiapkan audio…';

  @override
  String get preparingVideoAttachment => 'Menyiapkan video…';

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
  String get sendShortcutHintMac => '⌘⏎ untuk kirim';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ untuk kirim';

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
