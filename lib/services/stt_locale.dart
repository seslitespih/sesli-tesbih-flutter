/// Which speech-recognition languages the counter listens in, and in what
/// order it tries them. Pure Dart so it can be unit-tested
/// (see test/stt_locale_test.dart).
library;

/// Lower-cases and unifies the separator: "ar-MA", "ar_MA" and "AR_ma" are one id.
String _canon(String id) => id.toLowerCase().replaceAll('-', '_');

bool _isLanguage(String id, String language) {
  final c = _canon(id);
  return c == language || c.startsWith('${language}_');
}

String _languageOf(String id) => _canon(id).split('_').first;

/// App languages whose users read and chant the Arabic script. For them the
/// Arabic recogniser is tried first.
const Set<String> kArabicRecogniserLanguages = {'ar', 'ur'};

/// What the menu lets the user choose (stored by SttLanguageChoice).
const String kSttAuto = 'auto';
const String kSttArabic = 'ar';
const String kSttTurkish = 'tr';
const String kSttIndonesian = 'id';
const String kSttEnglish = 'en';
const String kSttFrench = 'fr';
const String kSttUrdu = 'ur';
const List<String> kSttChoices = [
  kSttAuto,
  kSttArabic,
  kSttTurkish,
  kSttIndonesian,
  kSttUrdu,
  kSttEnglish,
  kSttFrench,
];

/// The tag asked for when the recogniser did not list a variant itself.
const Map<String, String> kSttDefaultTags = {
  'ar': 'ar-SA',
  'tr': 'tr-TR',
  'id': 'id-ID',
  'en': 'en-US',
  'fr': 'fr-FR',
  'ur': 'ur-PK',
  'de': 'de-DE',
  'ru': 'ru-RU',
  'ms': 'ms-MY',
  'fa': 'fa-IR',
  'bn': 'bn-BD',
  'hi': 'hi-IN',
};

/// Ordered recogniser locales to try. The first one is used to start; the
/// counter moves on to the next when the recogniser rejects a language, and —
/// in automatic mode — when the user clearly speaks but the recogniser never
/// produces the dhikr (see SttLanguageRotator). '' means "the device's default
/// recogniser language" and is always the last resort.
///
/// WHY NOT JUST `locales()`
/// ------------------------
/// On Android 13+ the plugin lists only the languages installed for OFFLINE
/// recognition, and on phones without on-device recognition it never answers
/// at all. The online Google recogniser understands far more. So on Android a
/// language missing from [available] is still requested by its standard tag;
/// only iOS ([availableIsComplete]) gives a list that really means "no".
///
/// ORDER
/// -----
/// The dhikr are Arabic phrases. The Turkish model spells them in Latin
/// letters the matcher knows ("sübhanallah", "estağfirullah"), measured as the
/// best ear for Turkish speakers; the Arabic model is perfect for Arabic and
/// Urdu speakers (measured 40/40, where Turkish caught 26/40). Everyone else
/// starts on Turkish, then Arabic, then their own language — whichever counts
/// is remembered ([learned]) and used first next time.
List<String> sttLocaleCandidates({
  required String appLanguage,
  required List<String> available,
  String? systemLocaleId,
  String choice = kSttAuto,
  String? learned,
  bool availableIsComplete = false,
}) {
  final out = <String>[];
  final usedLanguages = <String>{};

  void addLanguage(String language) {
    if (language.isEmpty || usedLanguages.contains(language)) return;
    final id = _resolve(language, available, systemLocaleId,
        availableIsComplete: availableIsComplete);
    if (id == null) return;
    usedLanguages.add(language);
    out.add(id);
  }

  void addId(String id) {
    final language = _languageOf(id);
    if (language.isEmpty || usedLanguages.contains(language)) return;
    if (availableIsComplete &&
        available.isNotEmpty &&
        !available.any((a) => _canon(a) == _canon(id))) {
      return;
    }
    usedLanguages.add(language);
    out.add(id);
  }

  final arabicFirst = kArabicRecogniserLanguages.contains(appLanguage);
  final system = systemLocaleId == null ? '' : _languageOf(systemLocaleId);

  var deviceDefaultFirst = false;
  if (choice != kSttAuto && kSttChoices.contains(choice)) {
    addLanguage(choice);
  } else if (learned != null) {
    if (learned.isEmpty) {
      // the device default recogniser is what counted last time
      out.add('');
      deviceDefaultFirst = true;
    } else {
      addId(learned);
    }
  }
  addLanguage(arabicFirst ? 'ar' : 'tr');
  addLanguage(arabicFirst ? 'tr' : 'ar');
  addLanguage(appLanguage);
  addLanguage(system);
  if (!deviceDefaultFirst) out.add(''); // device default recogniser
  return out;
}

/// The recogniser id for [language]: the phone's own variant when it is that
/// language (ar-MA for Morocco understands the local accent best), else the
/// standard tag, else any listed variant. Null when [availableIsComplete] and
/// the recogniser does not offer the language at all.
String? _resolve(String language, List<String> available, String? system,
    {required bool availableIsComplete}) {
  final listed = available.where((id) => _isLanguage(id, language)).toList();
  if (system != null && _isLanguage(system, language)) {
    for (final id in listed) {
      if (_canon(id) == _canon(system)) return id;
    }
    if (listed.isEmpty && !availableIsComplete) return system;
  }
  final def = kSttDefaultTags[language] ?? language;
  for (final id in listed) {
    if (_canon(id) == _canon(def)) return id;
  }
  if (listed.isNotEmpty) return listed.first;
  if (availableIsComplete && available.isNotEmpty) return null;
  return def;
}

/// First candidate — the language a counter starts in.
String pickSttLocaleId({
  required String appLanguage,
  required List<String> available,
  String? systemLocaleId,
  String choice = kSttAuto,
  String? learned,
  bool availableIsComplete = false,
}) =>
    sttLocaleCandidates(
      appLanguage: appLanguage,
      available: available,
      systemLocaleId: systemLocaleId,
      choice: choice,
      learned: learned,
      availableIsComplete: availableIsComplete,
    ).first;

/// Recogniser locale list, fetched once per app run: `locales()` can take
/// seconds on Android (an ordered broadcast) or never answer (Android 13+
/// without on-device recognition), so a counter must not wait for it twice.
class SttLocaleCache {
  static List<String>? available;
  static void reset() => available = null;
}
