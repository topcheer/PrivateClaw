// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Desconectar';

  @override
  String get disconnectConfirmTitle => 'Sair desta sala?';

  @override
  String get disconnectConfirmBody =>
      'Você precisará de um novo convite para voltar, e as mensagens neste dispositivo serão apagadas.';

  @override
  String get entryTitle => 'Sessão privada de uso único';

  @override
  String get inviteInputLabel => 'Link de convite ou conteúdo do QR';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Escanear QR code';

  @override
  String get connectSessionButton => 'Entrar na sessão';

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
  String get sessionSectionMembers => 'Membros';

  @override
  String get sessionSectionActions => 'Ações';

  @override
  String get sessionLabel => 'Sessão';

  @override
  String get expiresLabel => 'Expira em';

  @override
  String get initialStatus =>
      'Escaneie um QR code do PrivateClaw ou cole um link de convite para iniciar uma sessão de uso único.';

  @override
  String get enterValidInvite =>
      'Cole ou escaneie um link de convite válido do PrivateClaw.';

  @override
  String get connectingRelay => 'Conectando ao relay do PrivateClaw…';

  @override
  String connectFailed(String error) {
    return 'Falha na conexão: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'O chat com criptografia de ponta a ponta aparecerá aqui quando a sessão se conectar.';

  @override
  String get emptyStateTitle => 'Escaneie seu primeiro convite';

  @override
  String get emptyStateBody =>
      'As salas são criadas pelo PrivateClaw no seu computador. Execute /privateclaw lá e escaneie o código QR de uso único exibido, ou cole o link de convite acima.';

  @override
  String get getPrivateClawButton => 'Obter PrivateClaw para desktop';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingGetStarted => 'Começar';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Passo $current de $total';
  }

  @override
  String get onboardingPage1Title =>
      'Conversa privada com o seu próprio assistente';

  @override
  String get onboardingPage1Body =>
      'Hearth Room é o cliente PrivateClaw para Mac. Entra numa sala alojada no seu próprio computador, por isso as suas mensagens chegam a um assistente que controla.';

  @override
  String get onboardingPage2Title => 'Entre com um convite de utilização única';

  @override
  String get onboardingPage2Body =>
      'A aplicação PrivateClaw gratuita no seu computador cria a sala e mostra um código QR. Digitalize-o com a câmara ou cole a ligação do convite.';

  @override
  String get onboardingPage3Title => 'Sem conta. Encriptação ponta a ponta.';

  @override
  String get onboardingPage3Body =>
      'As mensagens são encriptadas no seu Mac e só o anfitrião da sala as pode ler. O relé apenas encaminha texto encriptado.';

  @override
  String get onboardingPointNoAccount => 'Sem conta nem registo';

  @override
  String get onboardingPointEncrypted => 'O relé só vê texto encriptado';

  @override
  String get onboardingPointOpenSource =>
      'Código aberto, para auditar você mesmo';

  @override
  String get onboardingReplay => 'Ver a introdução novamente';

  @override
  String get menuEditTitle => 'Editar';

  @override
  String get menuWindowTitle => 'Janela';

  @override
  String get menuHelpTitle => 'Ajuda';

  @override
  String get menuUndo => 'Anular';

  @override
  String get menuRedo => 'Refazer';

  @override
  String get sendHintActive => 'Enviar mensagem criptografada…';

  @override
  String get sendHintInactive => 'Aguarde a sessão terminar de se conectar…';

  @override
  String get sendHintIdle => 'Entre em uma sala para começar a conversar…';

  @override
  String get connectStepRelay => 'Relay';

  @override
  String get connectStepHandshake => 'Handshake';

  @override
  String get connectStepJoined => 'Entrou';

  @override
  String get connectCancelled =>
      'Cancelado. Escaneie ou cole um convite quando quiser.';

  @override
  String inviteExpired(String ago) {
    return 'Este convite expirou há $ago. Peça ao anfitrião um novo.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'O relay $relay recusou a conexão. Verifique se está em execução e tente novamente.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'Não foi possível acessar $relay. Verifique sua conexão com a internet e tente novamente.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay não respondeu a tempo. Tente novamente em instantes.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Ainda tentando acessar $relay. Verifique se está online e se sua rede está funcionando.';
  }

  @override
  String get connectErrorSessionExpired =>
      'Esta sala expirou. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorSessionNotFound =>
      'Esta sala não existe mais. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorHostOffline =>
      'O computador que hospeda esta sala está offline. Peça ao anfitrião para iniciar o OpenClaw e tente novamente.';

  @override
  String get connectErrorSessionInUse =>
      'Esta sala já está aberta noutra app. Feche-a lá e tente novamente.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay não confirmou a sala a tempo. Tente novamente em instantes.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'O anfitrião da sala não respondeu. Peça ao anfitrião para verificar se o OpenClaw está em execução e tente novamente.';

  @override
  String get connectErrorInvalidKey =>
      'A chave do convite não corresponde a esta sala. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorRateLimited =>
      'Muitas tentativas. Aguarde um minuto antes de tentar novamente.';

  @override
  String get dateToday => 'Hoje';

  @override
  String get dateYesterday => 'Ontem';

  @override
  String get notificationExplainerTitle => 'Receba avisos das respostas';

  @override
  String get notificationExplainerBody =>
      'O Hearth Room pode avisar você quando o assistente ou alguém da sala responder com o app em segundo plano. O sistema pedirá permissão em seguida; você também pode pular por enquanto.';

  @override
  String get notificationExplainerEnable => 'Ativar notificações';

  @override
  String get notificationExplainerLater => 'Agora não';

  @override
  String get sendTooltip => 'Enviar';

  @override
  String sendFailed(String error) {
    return 'Falha no envio: $error';
  }

  @override
  String get sessionDisconnected =>
      'Sessão desconectada. Escaneie novamente para iniciar uma nova sessão PrivateClaw.';

  @override
  String get scanSheetTitle => 'Escanear um QR de convite do PrivateClaw';

  @override
  String get scanSheetHint =>
      'Se o simulador não puder escanear, cole o link de convite.';

  @override
  String get scanSheetPickPhoto => 'Ler a partir de uma foto';

  @override
  String get scanSheetPickPhotoLoading => 'Lendo foto…';

  @override
  String get scanSheetNoQrInPhoto =>
      'Nenhum código QR foi encontrado na foto selecionada.';

  @override
  String get scanSheetPhotoUnsupported =>
      'Este dispositivo ainda não consegue ler códigos QR de fotos salvas. Cole o link de convite.';

  @override
  String get scanSheetPhotoFailed => 'Não foi possível ler a foto selecionada.';

  @override
  String get scannerPermissionDenied =>
      'O acesso à câmera é necessário para leitura QR ao vivo. Você também pode escolher uma foto.';

  @override
  String get scannerUnsupported =>
      'A leitura ao vivo pela câmera não está disponível aqui. Escolha uma foto ou cole o link de convite.';

  @override
  String get scannerUnavailable =>
      'A leitura de QR está temporariamente indisponível. Escolha uma foto ou cole o link de convite.';

  @override
  String get scannerLoading => 'Iniciando câmera…';

  @override
  String get relayConnecting => 'Conectando ao relay…';

  @override
  String get relayHandshake =>
      'Relay conectado. Finalizando o handshake criptografado…';

  @override
  String relayConnectionError(String details) {
    return 'Erro de conexão: $details';
  }

  @override
  String get relaySessionClosed => 'Sessão encerrada.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Sessão encerrada: $reason';
  }

  @override
  String relayError(String details) {
    return 'Erro do relay: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Evento de relay desconhecido recebido: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Tipo de mensagem criptografada desconhecido recebido: $payloadType';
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
  String get welcomeFallback => 'PrivateClaw conectado.';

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
    return 'Chat em grupo • $count participantes';
  }

  @override
  String get groupModeLabel => 'Modo: chat em grupo';

  @override
  String currentAppLabel(String label) {
    return 'Este app: $label';
  }

  @override
  String get preparingAudioAttachment => 'Preparando áudio…';

  @override
  String get preparingVideoAttachment => 'Preparando vídeo…';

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

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Desconectar';

  @override
  String get disconnectConfirmTitle => 'Sair desta sala?';

  @override
  String get disconnectConfirmBody =>
      'Você precisará de um novo convite para voltar, e as mensagens neste dispositivo serão apagadas.';

  @override
  String get entryTitle => 'Sessão privada de uso único';

  @override
  String get inviteInputLabel => 'Link de convite ou conteúdo do QR';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Escanear QR code';

  @override
  String get connectSessionButton => 'Entrar na sessão';

  @override
  String get sessionSectionRoom => 'Sala';

  @override
  String get sessionSectionMembers => 'Membros';

  @override
  String get sessionSectionActions => 'Ações';

  @override
  String get sessionLabel => 'Sessão';

  @override
  String get expiresLabel => 'Expira em';

  @override
  String get initialStatus =>
      'Escaneie um QR code do PrivateClaw ou cole um link de convite para iniciar uma sessão de uso único.';

  @override
  String get enterValidInvite =>
      'Cole ou escaneie um link de convite válido do PrivateClaw.';

  @override
  String get connectingRelay => 'Conectando ao relay do PrivateClaw…';

  @override
  String connectFailed(String error) {
    return 'Falha na conexão: $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'O chat com criptografia de ponta a ponta aparecerá aqui quando a sessão se conectar.';

  @override
  String get emptyStateTitle => 'Escaneie seu primeiro convite';

  @override
  String get emptyStateBody =>
      'As salas são criadas pelo PrivateClaw no seu computador. Execute /privateclaw lá e escaneie o código QR de uso único exibido, ou cole o link de convite acima.';

  @override
  String get getPrivateClawButton => 'Obter PrivateClaw para desktop';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingGetStarted => 'Começar';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Etapa $current de $total';
  }

  @override
  String get onboardingPage1Title =>
      'Conversa privada com o seu próprio assistente';

  @override
  String get onboardingPage1Body =>
      'O Hearth Room é o cliente do PrivateClaw para Mac. Ele entra em uma sala hospedada no seu próprio computador, então suas mensagens chegam a um assistente que você controla.';

  @override
  String get onboardingPage2Title => 'Entre com um convite de uso único';

  @override
  String get onboardingPage2Body =>
      'O aplicativo gratuito PrivateClaw no seu computador cria a sala e mostra um código QR. Escaneie com a câmera ou cole o link do convite.';

  @override
  String get onboardingPage3Title =>
      'Sem conta. Criptografia de ponta a ponta.';

  @override
  String get onboardingPage3Body =>
      'As mensagens são criptografadas no seu Mac e só o anfitrião da sala pode lê-las. O relé apenas encaminha texto criptografado.';

  @override
  String get onboardingPointNoAccount => 'Sem conta nem cadastro';

  @override
  String get onboardingPointEncrypted => 'O relé só vê texto criptografado';

  @override
  String get onboardingPointOpenSource => 'Código aberto, para você auditar';

  @override
  String get onboardingReplay => 'Ver a introdução de novo';

  @override
  String get menuEditTitle => 'Editar';

  @override
  String get menuWindowTitle => 'Janela';

  @override
  String get menuHelpTitle => 'Ajuda';

  @override
  String get menuUndo => 'Desfazer';

  @override
  String get menuRedo => 'Refazer';

  @override
  String get sendHintActive => 'Enviar mensagem criptografada…';

  @override
  String get sendHintInactive => 'Aguarde a sessão terminar de se conectar…';

  @override
  String get sendHintIdle => 'Entre em uma sala para começar a conversar…';

  @override
  String get connectStepRelay => 'Relay';

  @override
  String get connectStepHandshake => 'Handshake';

  @override
  String get connectStepJoined => 'Entrou';

  @override
  String get connectCancelled =>
      'Cancelado. Escaneie ou cole um convite quando quiser.';

  @override
  String inviteExpired(String ago) {
    return 'Este convite expirou há $ago. Peça ao anfitrião um novo.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'O relay $relay recusou a conexão. Verifique se está em execução e tente novamente.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'Não foi possível acessar $relay. Verifique sua conexão com a internet e tente novamente.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay não respondeu a tempo. Tente novamente em instantes.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Ainda tentando acessar $relay. Verifique se está online e se sua rede está funcionando.';
  }

  @override
  String get connectErrorSessionExpired =>
      'Esta sala expirou. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorSessionNotFound =>
      'Esta sala não existe mais. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorHostOffline =>
      'O computador que hospeda esta sala está offline. Peça ao anfitrião para iniciar o OpenClaw e tente novamente.';

  @override
  String get connectErrorSessionInUse =>
      'Esta sala já está aberta em outro aplicativo. Feche-a lá e tente novamente.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay não confirmou a sala a tempo. Tente novamente em instantes.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'O anfitrião da sala não respondeu. Peça ao anfitrião para verificar se o OpenClaw está em execução e tente novamente.';

  @override
  String get connectErrorInvalidKey =>
      'A chave do convite não corresponde a esta sala. Peça ao anfitrião um novo convite.';

  @override
  String get connectErrorRateLimited =>
      'Muitas tentativas. Aguarde um minuto antes de tentar novamente.';

  @override
  String get dateToday => 'Hoje';

  @override
  String get dateYesterday => 'Ontem';

  @override
  String get notificationExplainerTitle => 'Receba avisos das respostas';

  @override
  String get notificationExplainerBody =>
      'O Hearth Room pode avisar você quando o assistente ou alguém da sala responder com o app em segundo plano. O sistema pedirá permissão em seguida; você também pode pular por enquanto.';

  @override
  String get notificationExplainerEnable => 'Ativar notificações';

  @override
  String get notificationExplainerLater => 'Agora não';

  @override
  String get sendTooltip => 'Enviar';

  @override
  String sendFailed(String error) {
    return 'Falha no envio: $error';
  }

  @override
  String get sessionDisconnected =>
      'Sessão desconectada. Escaneie novamente para iniciar uma nova sessão PrivateClaw.';

  @override
  String get scanSheetTitle => 'Escanear um QR de convite do PrivateClaw';

  @override
  String get scanSheetHint =>
      'Se o simulador não puder escanear, cole o link de convite.';

  @override
  String get scanSheetPickPhoto => 'Ler a partir de uma foto';

  @override
  String get scanSheetPickPhotoLoading => 'Lendo foto…';

  @override
  String get scanSheetNoQrInPhoto =>
      'Nenhum código QR foi encontrado na foto selecionada.';

  @override
  String get scanSheetPhotoUnsupported =>
      'Este dispositivo ainda não consegue ler códigos QR de fotos salvas. Cole o link de convite.';

  @override
  String get scanSheetPhotoFailed => 'Não foi possível ler a foto selecionada.';

  @override
  String get scannerPermissionDenied =>
      'O acesso à câmera é necessário para leitura QR ao vivo. Você também pode escolher uma foto.';

  @override
  String get scannerUnsupported =>
      'A leitura ao vivo pela câmera não está disponível aqui. Escolha uma foto ou cole o link de convite.';

  @override
  String get scannerUnavailable =>
      'A leitura de QR está temporariamente indisponível. Escolha uma foto ou cole o link de convite.';

  @override
  String get scannerLoading => 'Iniciando câmera…';

  @override
  String get relayConnecting => 'Conectando ao relay…';

  @override
  String get relayHandshake =>
      'Relay conectado. Finalizando o handshake criptografado…';

  @override
  String relayConnectionError(String details) {
    return 'Erro de conexão: $details';
  }

  @override
  String get relaySessionClosed => 'Sessão encerrada.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Sessão encerrada: $reason';
  }

  @override
  String relayError(String details) {
    return 'Erro do relay: $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Evento de relay desconhecido recebido: $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Tipo de mensagem criptografada desconhecido recebido: $payloadType';
  }

  @override
  String get welcomeFallback => 'PrivateClaw conectado.';

  @override
  String sessionRenewedNotice(String expiresAt, String remaining) {
    return 'Session renewed. New expiry: $expiresAt ($remaining left).';
  }

  @override
  String groupChatSummary(int count) {
    return 'Chat em grupo • $count participantes';
  }

  @override
  String get groupModeLabel => 'Modo: chat em grupo';

  @override
  String currentAppLabel(String label) {
    return 'Este app: $label';
  }

  @override
  String get preparingAudioAttachment => 'Preparando áudio…';

  @override
  String get preparingVideoAttachment => 'Preparando vídeo…';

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
  String get photoLibraryPermissionDenied =>
      'Photo access is required to browse recent images.';

  @override
  String get filePickerTooltip => 'Files';

  @override
  String get voiceRecordingSlideUpToCancel =>
      'Release to send · slide up to cancel';

  @override
  String get voiceRecordingReleaseToCancel => 'Release to cancel';
}
