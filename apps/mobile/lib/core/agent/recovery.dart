import 'package:kuralvi_domain/kuralvi_domain.dart';

/// Deterministic user-facing recovery guidance (`docs/07` §5).
final class RecoveryAction {
  const RecoveryAction({
    required this.code,
    required this.messageTa,
    required this.messageEn,
    required this.spokenTa,
    required this.spokenEn,
    required this.shouldRetry,
    required this.fallbackAction,
  });

  final String code;
  final String messageTa;
  final String messageEn;
  final String spokenTa;
  final String spokenEn;
  final bool shouldRetry;
  final String fallbackAction;
}

/// Maps typed [DomainError]s and runtime voice/tool failures (`docs/07` §5)
/// into spoken Tamil and concise English prompts with zero technical jargon.
final class AgentRecovery {
  const AgentRecovery._();

  static RecoveryAction fromDomainError(DomainError err) {
    return switch (err.code) {
      DomainErrorCode.infeasible => RecoveryAction(
        code: err.code.name,
        messageTa:
            'குழு திறன் போதவில்லை. எண்ணிக்கை அல்லது நாளை மாற்றிப் பாருங்கள்.',
        messageEn: err.message,
        spokenTa:
            'குழுவின் தற்போதைய திறன் போதாது. நாளை நீட்டிக்கவா அல்லது '
            'எண்ணிக்கையைக் குறைக்கவா?',
        spokenEn:
            'Current group capacity is short. Extend deadline or adjust '
            'quantity?',
        shouldRetry: false,
        fallbackAction: 'suggest_extension_or_adjust',
      ),
      DomainErrorCode.validation => RecoveryAction(
        code: err.code.name,
        messageTa:
            'தகவல் முழுமையாக இல்லை அல்லது சரியில்லை. மீண்டும் சரிபார்க்கவும்.',
        messageEn: err.message,
        spokenTa:
            'இந்த விவரம் சரியில்லை. சரியான எண்ணிக்கையைச் சொல்லுங்கள் '
            'அல்லது தட்டச்சு செய்யுங்கள்.',
        spokenEn:
            'Some details are missing or invalid. Please confirm or type '
            'them.',
        shouldRetry: true,
        fallbackAction: 'ask_missing_or_keypad',
      ),
      DomainErrorCode.staleVersion => RecoveryAction(
        code: err.code.name,
        messageTa:
            'புதிய மாற்றம் வந்துள்ளது. புதுப்பிக்கப்பட்ட பரிந்துரையைப் '
            'பாருங்கள்.',
        messageEn: err.message,
        spokenTa:
            'புதிய பதிவு வந்ததால் பழைய பரிந்துரை மாற்றப்பட்டது. புதியதைப் '
            'பார்க்கலாமா?',
        spokenEn:
            'Data changed elsewhere. Please review the refreshed suggestion.',
        shouldRetry: true,
        fallbackAction: 'reload_fresh_proposal',
      ),
      DomainErrorCode.notAuthorised => RecoveryAction(
        code: err.code.name,
        messageTa: 'இந்த செயலுக்கு அனுமதி அல்லது PIN தேவை.',
        messageEn: err.message,
        spokenTa: 'இதற்குத் தலைவர் அனுமதி அல்லது PIN சரிபார்ப்பு தேவை.',
        spokenEn: 'This action needs leader authorisation or PIN verification.',
        shouldRetry: false,
        fallbackAction: 'request_pin_or_leader',
      ),
      DomainErrorCode.ledgerMismatch => RecoveryAction(
        code: err.code.name,
        messageTa:
            'பட்டுவாடா கணக்குத் தொகை ஒத்துப்போகவில்லை. மீண்டும் '
            'கணக்கிடவும்.',
        messageEn: err.message,
        spokenTa:
            'மொத்தப் பணக் கணக்குப் பொருந்தவில்லை. மீண்டும் கணக்கிட்டுச் '
            'சரிபார்க்கவும்.',
        spokenEn: 'Ledger totals do not balance. Recompute before publishing.',
        shouldRetry: false,
        fallbackAction: 'recompute_ledger',
      ),
      DomainErrorCode.quorumNotMet => RecoveryAction(
        code: err.code.name,
        messageTa:
            'விடுவிக்க இரண்டு ஒப்புதல்கள் மற்றும் சர்ச்சைகள் '
            'முடிந்திருக்க வேண்டும்.',
        messageEn: err.message,
        spokenTa: 'பணம் வெளியிடத் தேவையான ஒப்புதல்கள் இன்னும் கிடைக்கவில்லை.',
        spokenEn:
            'Required approvals or open dispute resolutions are still pending.',
        shouldRetry: false,
        fallbackAction: 'await_approvals',
      ),
    };
  }

  static RecoveryAction fromRuntimeFailure(String failureCode) {
    return switch (failureCode) {
      'stt_low_confidence' => const RecoveryAction(
        code: 'stt_low_confidence',
        messageTa:
            'சரியாகக் கேட்கவில்லை. மீண்டும் பேசவும் அல்லது விசைப்பலகை '
            'பயன்படுத்தவும்.',
        messageEn: 'Could not hear clearly. Please repeat or use the keypad.',
        spokenTa: 'சரியாகக் கேட்கவில்லை, மீண்டும் சொல்லுங்கள்.',
        spokenEn: 'Please repeat that clearly.',
        shouldRetry: true,
        fallbackAction: 'retry_voice_then_keypad',
      ),
      'slm_oom' => const RecoveryAction(
        code: 'slm_oom',
        messageTa:
            'உள்ளூர் உதவியாளர் நிறுத்தப்பட்டது. நேரடி விதிகள் முறையில் '
            'தொடர்கிறது.',
        messageEn: 'Local helper paused for memory; using deterministic rules.',
        spokenTa: 'இப்போது எளிய முறையில் உங்கள் தகவலைப் பதிவு செய்கிறேன்.',
        spokenEn: 'Continuing with deterministic extraction.',
        shouldRetry: false,
        fallbackAction: 'rules_nlu_and_keypad',
      ),
      'cloud_consent_denied' || 'offline' => const RecoveryAction(
        code: 'offline',
        messageTa:
            'ஆஃப்லைன் முறையில் செயல்படுகிறது. தரவு தொலைபேசியில் '
            'சேமிக்கப்படும்.',
        messageEn: 'Working offline. Changes are saved safely on this device.',
        spokenTa:
            'இணையம் இல்லாவிட்டாலும் உங்கள் பதிவு பாதுகாப்பாகச் '
            'சேமிக்கப்படும்.',
        spokenEn: 'Working offline safely on this device.',
        shouldRetry: false,
        fallbackAction: 'offline_rules_mode',
      ),
      'tool_timeout' || 'tool_validation_error' => RecoveryAction(
        code: failureCode,
        messageTa: 'செயல் முடிவடையவில்லை. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.',
        messageEn: 'Action could not complete cleanly. Please try again.',
        spokenTa: 'சிறிய தடங்கல் ஏற்பட்டது. மீண்டும் முயற்சி செய்யலாமா?',
        spokenEn: 'Action could not complete. Try again?',
        shouldRetry: true,
        fallbackAction: 'manual_keypad_or_retry',
      ),
      _ => const RecoveryAction(
        code: 'unknown',
        messageTa: 'எதிர்பாராத பிழை. மீண்டும் முயற்சிக்கவும்.',
        messageEn: 'Unexpected error. Please try again.',
        spokenTa: 'தடங்கல் ஏற்பட்டது. மீண்டும் சொல்லுங்கள்.',
        spokenEn: 'Something went wrong. Please retry.',
        shouldRetry: true,
        fallbackAction: 'return_to_idle',
      ),
    };
  }
}
