// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Hearth Room';

  @override
  String get disconnectTooltip => 'Déconnecter';

  @override
  String get disconnectConfirmTitle => 'Quitter ce salon ?';

  @override
  String get disconnectConfirmBody =>
      'Il faudra une nouvelle invitation pour revenir, et les messages de cet appareil seront effacés.';

  @override
  String get entryTitle => 'Session privée à usage unique';

  @override
  String get inviteInputLabel => 'Lien d’invitation ou contenu QR';

  @override
  String get inviteInputHint => 'privateclaw://connect?payload=...';

  @override
  String get scanQrButton => 'Scanner le QR code';

  @override
  String get connectSessionButton => 'Rejoindre la session';

  @override
  String get showSessionQrButton => 'Show current QR';

  @override
  String get savedSessionsButton => 'Saved sessions';

  @override
  String get savedSessionsTitle => 'Saved sessions';

  @override
  String get savedSessionsEmpty => 'No saved sessions yet.';

  @override
  String get sessionSectionRoom => 'Salon';

  @override
  String get sessionSectionMembers => 'Membres';

  @override
  String get sessionSectionActions => 'Actions';

  @override
  String get sessionLabel => 'Session';

  @override
  String get expiresLabel => 'Expiration';

  @override
  String get initialStatus =>
      'Scannez un QR code PrivateClaw ou collez un lien d’invitation pour démarrer une session à usage unique.';

  @override
  String get enterValidInvite =>
      'Collez ou scannez un lien d’invitation PrivateClaw valide.';

  @override
  String get connectingRelay => 'Connexion au relais PrivateClaw…';

  @override
  String connectFailed(String error) {
    return 'Échec de la connexion : $error';
  }

  @override
  String get encryptedChatPlaceholder =>
      'Le chat chiffré de bout en bout apparaîtra ici une fois la session connectée.';

  @override
  String get emptyStateTitle => 'Scannez votre première invitation';

  @override
  String get emptyStateBody =>
      'Les salons sont créés par PrivateClaw sur votre ordinateur. Lancez /privateclaw là-bas, puis scannez le QR code à usage unique affiché, ou collez le lien d\'invitation ci-dessus.';

  @override
  String get getPrivateClawButton => 'Obtenir PrivateClaw pour ordinateur';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String onboardingStepLabel(String current, String total) {
    return 'Étape $current sur $total';
  }

  @override
  String get onboardingPage1Title =>
      'Une conversation privée avec votre propre assistant';

  @override
  String get onboardingPage1Body =>
      'Hearth Room est le client Mac de PrivateClaw. Il rejoint un salon hébergé sur votre propre ordinateur : vos messages n\'atteignent qu\'un assistant que vous contrôlez.';

  @override
  String get onboardingPage2Title =>
      'Rejoindre avec une invitation à usage unique';

  @override
  String get onboardingPage2Body =>
      'L\'application PrivateClaw gratuite sur votre ordinateur crée le salon et affiche un code QR. Scannez-le avec la caméra ou collez le lien d\'invitation.';

  @override
  String get onboardingPage3Title => 'Pas de compte. Chiffré de bout en bout.';

  @override
  String get onboardingPage3Body =>
      'Les messages sont chiffrés sur votre Mac et seul l\'hôte du salon peut les lire. Le relais ne fait que transmettre du texte chiffré.';

  @override
  String get onboardingPointNoAccount => 'Ni compte ni inscription';

  @override
  String get onboardingPointEncrypted =>
      'Le relais ne voit que du texte chiffré';

  @override
  String get onboardingPointOpenSource => 'Open source, à auditer vous-même';

  @override
  String get onboardingReplay => 'Revoir l\'introduction';

  @override
  String get menuEditTitle => 'Édition';

  @override
  String get menuWindowTitle => 'Fenêtre';

  @override
  String get menuHelpTitle => 'Aide';

  @override
  String get menuUndo => 'Annuler';

  @override
  String get menuRedo => 'Rétablir';

  @override
  String get sendHintActive => 'Envoyer un message chiffré…';

  @override
  String get sendHintInactive =>
      'Patientez pendant la connexion de la session…';

  @override
  String get sendHintIdle => 'Rejoignez un salon pour commencer à discuter…';

  @override
  String get connectStepRelay => 'Relai';

  @override
  String get connectStepHandshake => 'Négociation';

  @override
  String get connectStepJoined => 'Rejoint';

  @override
  String get connectCancelled =>
      'Annulé. Scannez ou collez une invitation quand vous êtes prêt.';

  @override
  String inviteExpired(String ago) {
    return 'Cette invitation a expiré il y a $ago. Demandez-en une nouvelle à l\'hôte.';
  }

  @override
  String connectErrorRefused(String relay) {
    return 'Le relai $relay a refusé la connexion. Vérifiez qu\'il est démarré et réessayez.';
  }

  @override
  String connectErrorNetwork(String relay) {
    return 'Impossible d\'atteindre $relay. Vérifiez votre connexion internet et réessayez.';
  }

  @override
  String connectErrorTimeout(String relay) {
    return '$relay n\'a pas répondu à temps. Réessayez dans un instant.';
  }

  @override
  String connectStillTrying(String relay) {
    return 'Toujours en train d\'essayer d\'atteindre $relay. Vérifiez qu\'il est en ligne et que votre réseau fonctionne.';
  }

  @override
  String get connectErrorSessionExpired =>
      'Ce salon a expiré. Demandez une nouvelle invitation à l\'hôte.';

  @override
  String get connectErrorSessionNotFound =>
      'Ce salon n\'existe plus. Demandez une nouvelle invitation à l\'hôte.';

  @override
  String get connectErrorHostOffline =>
      'L\'ordinateur hôte de ce salon est hors ligne. Demandez à l\'hôte de démarrer OpenClaw, puis réessayez.';

  @override
  String get connectErrorSessionInUse =>
      'Ce salon est déjà ouvert dans une autre app. Fermez-le là-bas, puis réessayez.';

  @override
  String connectErrorAttachTimeout(String relay) {
    return '$relay n\'a pas confirmé le salon à temps. Réessayez dans un moment.';
  }

  @override
  String get connectErrorHandshakeTimeout =>
      'L\'hôte du salon n\'a pas répondu. Demandez à l\'hôte de vérifier qu\'OpenClaw est en cours d\'exécution, puis réessayez.';

  @override
  String get connectErrorInvalidKey =>
      'La clé de l\'invitation ne correspond pas à ce salon. Demandez-en une nouvelle à l\'hôte.';

  @override
  String get connectErrorRateLimited =>
      'Trop de tentatives. Attendez une minute avant de réessayer.';

  @override
  String get dateToday => 'Aujourd\'hui';

  @override
  String get dateYesterday => 'Hier';

  @override
  String get notificationExplainerTitle =>
      'Recevez les réponses en notification';

  @override
  String get notificationExplainerBody =>
      'Hearth Room peut vous prévenir lorsque votre assistant ou quelqu\'un dans le salon répond pendant que l\'app est en arrière-plan. Le système demandera l\'autorisation ensuite ; vous pouvez aussi passer pour l\'instant.';

  @override
  String get notificationExplainerEnable => 'Activer les notifications';

  @override
  String get notificationExplainerLater => 'Pas maintenant';

  @override
  String get sendTooltip => 'Envoyer';

  @override
  String sendFailed(String error) {
    return 'Échec de l’envoi : $error';
  }

  @override
  String get sessionDisconnected =>
      'Session déconnectée. Scannez de nouveau pour démarrer une nouvelle session PrivateClaw.';

  @override
  String get scanSheetTitle => 'Scanner un QR code d’invitation PrivateClaw';

  @override
  String get scanSheetHint =>
      'Si le simulateur ne peut pas scanner, collez le lien d’invitation à la place.';

  @override
  String get scanSheetPickPhoto => 'Lire depuis une photo';

  @override
  String get scanSheetPickPhotoLoading => 'Lecture de la photo…';

  @override
  String get scanSheetNoQrInPhoto =>
      'Aucun code QR n’a été trouvé dans la photo sélectionnée.';

  @override
  String get scanSheetPhotoUnsupported =>
      'Cet appareil ne peut pas encore lire les QR codes depuis les photos enregistrées. Collez le lien d’invitation.';

  @override
  String get scanSheetPhotoFailed =>
      'Impossible de lire la photo sélectionnée.';

  @override
  String get scannerPermissionDenied =>
      'L’accès à la caméra est nécessaire pour le scan QR en direct. Vous pouvez aussi choisir une photo.';

  @override
  String get scannerUnsupported =>
      'Le scan caméra en direct n’est pas disponible ici. Choisissez une photo ou collez le lien d’invitation.';

  @override
  String get scannerUnavailable =>
      'Le scan QR est temporairement indisponible. Choisissez une photo ou collez le lien d’invitation.';

  @override
  String get scannerLoading => 'Démarrage de la caméra…';

  @override
  String get relayConnecting => 'Connexion au relais…';

  @override
  String get relayHandshake =>
      'Relais connecté. Finalisation de la poignée de main chiffrée…';

  @override
  String relayConnectionError(String details) {
    return 'Erreur de connexion : $details';
  }

  @override
  String get relaySessionClosed => 'Session fermée.';

  @override
  String relaySessionClosedWithReason(String reason) {
    return 'Session fermée : $reason';
  }

  @override
  String relayError(String details) {
    return 'Erreur du relais : $details';
  }

  @override
  String relayUnknownEvent(String eventType) {
    return 'Événement de relais inconnu reçu : $eventType';
  }

  @override
  String relayUnknownPayload(String payloadType) {
    return 'Type de message chiffré inconnu reçu : $payloadType';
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
  String get welcomeFallback => 'PrivateClaw est connecté.';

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
    return 'Discussion de groupe • $count participants';
  }

  @override
  String get groupModeLabel => 'Mode : discussion de groupe';

  @override
  String currentAppLabel(String label) {
    return 'Cette app : $label';
  }

  @override
  String get preparingAudioAttachment => 'Préparation de l’audio…';

  @override
  String get preparingVideoAttachment => 'Préparation de la vidéo…';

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
  String get sendShortcutHintMac => '⌘⏎ pour envoyer';

  @override
  String get sendShortcutHintControl => 'Ctrl+⏎ pour envoyer';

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
