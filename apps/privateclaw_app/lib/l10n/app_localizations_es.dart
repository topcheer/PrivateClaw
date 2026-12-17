// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Desconectar';

  @override
  String get disconnectConfirmTitle => '¿Salir de esta sala?';

  @override
  String get disconnectConfirmBody =>
      'Necesitarás una nueva invitación para volver y los mensajes de este dispositivo se borrarán.';

  @override
  String get entryTitle => 'Sesión privada de un solo uso';

  @override
  String get inviteInputLabel => 'Enlace de invitación o contenido QR';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Escanear código QR';

  @override
  String get connectSessionButton => 'Unirse a la sesión';

  @override
  String get showSessionQrButton => 'Show current QR';

  @override
  String get savedSessionsButton => 'Saved sessions';

  @override
  String get savedSessionsTitle => 'Saved sessions';

  @override
  String get savedSessionsEmpty => 'No saved sessions yet.';

  @override
  String get sessionSectionRoom => 'Sala';

  @override
  String get sessionSectionMembers => 'Miembros';

  @override
  String get sessionSectionActions => 'Acciones';

  @override
  String get sessionLabel => 'Sesión';

  @override
  String get expiresLabel => 'Caduca';

  @override
  String get initialStatus =>
      'Escanea un código QR de PrivateClaw o pega un enlace de invitación para iniciar una sesión de un solo uso.';

  @override
  String get enterValidInvite =>
      'Pega o escanea un enlace de invitación válido de PrivateClaw.';

  @override
  String get connectingRelay => 'Conectando al relay de PrivateClaw…';

  @override
  String connectFailed(String error) {
    return 'Error al conectar: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'El chat cifrado de extremo a extremo aparecerá aquí cuando la sesión se conecte.';

  @override
  String get emptyStateTitle => 'Escanea tu primera invitación';

  @override
  String get emptyStateBody =>
      'Las salas se crean con PrivateClaw en tu ordenador. Ejecuta /privateclaw ahí y escanea el código QR de un solo uso que muestra, o pega arriba el enlace de invitación.';

  @override
  String get getPrivateClawButton => 'Obtener PrivateClaw para escritorio';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingGetStarted => 'Empezar';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingPage1Title => 'Chat privado con tu propio asistente';

  @override
  String get onboardingPage1Body =>
      'Hearth Room es el cliente de PrivateClaw para Mac. Se une a una sala alojada en tu propio ordenador, así que tus mensajes llegan a un asistente que tú controlas.';

  @override
  String get onboardingPage2Title => 'Únete con una invitación de un solo uso';

  @override
  String get onboardingPage2Body =>
      'La app de escritorio gratuita de PrivateClaw en tu ordenador crea la sala y muestra un código QR. Escanéalo con la cámara o pega el enlace de invitación.';

  @override
  String get onboardingPage3Title =>
      'Sin cuenta. Cifrado de extremo a extremo.';

  @override
  String get onboardingPage3Body =>
      'Los mensajes se cifran en tu Mac y solo el anfitrión de la sala puede leerlos. El relé solo reenvía texto cifrado.';

  @override
  String get onboardingPointNoAccount => 'Sin cuenta ni registro';

  @override
  String get onboardingPointEncrypted => 'El relé solo ve texto cifrado';

  @override
  String get onboardingPointOpenSource =>
      'Código abierto: puedes auditarlo tú mismo';

  @override
  String get onboardingReplay => 'Ver la introducción de nuevo';

  @override
  String get menuEditTitle => 'Editar';

  @override
  String get menuWindowTitle => 'Ventana';

  @override
  String get menuHelpTitle => 'Ayuda';

  @override
  String get menuUndo => 'Deshacer';

  @override
  String get menuRedo => 'Rehacer';

  @override
  String get sendHintActive => 'Enviar un mensaje cifrado…';

  @override
  String get sendHintInactive =>
      'Espera a que la sesión termine de conectarse…';

  @override
  String get sendHintIdle => 'Únete a una sala para empezar a chatear…';

  @override
  String get connectStepRelay => 'Relay';

  @override
  String get connectStepHandshake => 'Handshake';

  @override
  String get connectStepJoined => 'Unido';

  @override
  String get connectCancelled =>
      'Cancelado. Escanea o pega una invitación cuando quieras.';

  @override
  String inviteExpired(String ago) {
    return 'Esta invitación caducó hace $ago. Pide al anfitrión una nueva.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'El relay $relay rechazó la conexión. Comprueba que esté en marcha e inténtalo de nuevo.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'No se puede conectar con $relay. Revisa tu conexión a internet e inténtalo de nuevo.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay no respondió a tiempo. Inténtalo de nuevo en un momento.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Sigue intentando conectar con $relay. Comprueba que esté en línea y que tu red funcione.';
  }

  @override
  String get connectErrorSessionExpired =>
      'Esta sala ha caducado. Pide al anfitrión una nueva invitación.';

  @override
  String get connectErrorSessionNotFound =>
      'Esta sala ya no existe. Pide al anfitrión una nueva invitación.';

  @override
  String get connectErrorHostOffline =>
      'El ordenador que aloja esta sala está desconectado. Pide al anfitrión que inicie OpenClaw y vuelve a intentarlo.';

  @override
  String get connectErrorSessionInUse =>
      'Esta sala ya está abierta en otra app. Ciérrala allí y vuelve a intentarlo.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay no confirmó la sala a tiempo. Vuelve a intentarlo en un momento.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'El anfitrión de la sala no respondió. Pide al anfitrión que compruebe que OpenClaw está en ejecución y vuelve a intentarlo.';

  @override
  String get connectErrorInvalidKey =>
      'La clave de la invitación no corresponde a esta sala. Pide al anfitrión una nueva.';

  @override
  String get connectErrorRateLimited =>
      'Demasiados intentos. Espera un minuto antes de volver a intentarlo.';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get notificationExplainerTitle => 'Recibe avisos de las respuestas';

  @override
  String get notificationExplainerBody =>
      'Hearth Room puede avisarte cuando tu asistente o alguien de la sala responda con la app en segundo plano. El sistema te pedirá permiso a continuación; también puedes saltarlo por ahora.';

  @override
  String get notificationExplainerEnable => 'Activar avisos';

  @override
  String get notificationExplainerLater => 'Ahora no';

  @override
  String get sendTooltip => 'Enviar';

  @override
  String sendFailed(String error) {
    return 'Error al enviar: $error';
  }

  @override
  String get sessionDisconnected =>
      'Sesión desconectada. Escanea de nuevo para iniciar una nueva sesión de PrivateClaw.';

  @override
  String get scanSheetTitle => 'Escanear un QR de invitación de PrivateClaw';

  @override
  String get scanSheetHint =>
      'Si el simulador no puede escanear, pega el enlace de invitación en su lugar.';

  @override
  String get scanSheetPickPhoto => 'Leer desde una foto';

  @override
  String get scanSheetPickPhotoLoading => 'Leyendo foto…';

  @override
  String get scanSheetNoQrInPhoto =>
      'No se encontró ningún código QR en la foto seleccionada.';

  @override
  String get scanSheetPhotoUnsupported =>
      'Este dispositivo aún no puede leer códigos QR desde fotos guardadas. Pega el enlace de invitación.';

  @override
  String get scanSheetPhotoFailed => 'No se pudo leer la foto seleccionada.';

  @override
  String get scannerPermissionDenied =>
      'Se necesita acceso a la cámara para escanear QR en vivo. También puedes elegir una foto.';

  @override
  String get scannerUnsupported =>
      'El escaneo en vivo con cámara no está disponible aquí. Elige una foto o pega el enlace de invitación.';

  @override
  String get scannerUnavailable =>
      'El escaneo QR no está disponible temporalmente. Elige una foto o pega el enlace de invitación.';

  @override
  String get scannerLoading => 'Iniciando cámara…';

  @override
  String get relayConnecting => 'Conectando al relay…';

  @override
  String get relayHandshake =>
      'Relay conectado. Finalizando el saludo cifrado…';

  @override
  String relayConnectionError(String details) {
    return 'Error de conexión: $details';
  }

  @override
  String get relaySessionClosed => 'Sesión cerrada.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Sesión cerrada: $reason';
  }

  @override
  String relayError(String details) {
    return 'Error del relay: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Se recibió un evento de relay desconocido: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Se recibió un tipo de mensaje cifrado desconocido: $payloadType';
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
  String get welcomeFallback => 'PrivateClaw está conectado.';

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
    return 'Chat grupal • $count participantes';
  }

  @override
  String get groupModeLabel => 'Modo: chat grupal';

  @override
  String currentAppLabel(String label) {
    return 'Esta app: $label';
  }

  @override
  String get preparingAudioAttachment => 'Preparando audio…';

  @override
  String get preparingVideoAttachment => 'Preparando video…';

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
  String get sendShortcutHintMac => '⌘⏎ para enviar';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ para enviar';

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
