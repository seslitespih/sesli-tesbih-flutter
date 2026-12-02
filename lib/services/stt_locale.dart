/// Which speech-recognition language the counter listens in.
/// Pure Dart so it can be unit-tested (see test/stt_locale_test.dart).
library;

/// Lower-cases and unifies the separator: "ar-MA", "ar_MA" and "AR_ma" are one id.
String _canon(String id) => id.toLowerCase().replaceAll('-', '_');

bool _isLanguage(String id, String language) {
  final c = _canon(id);
  return c == language || c.startsWith('${language}_');
}

/// Returns the recogniser locale id to hand to `listen()`, or '' for "the
/// device default".
///
/// The counter used to listen in Turkish for EVERYONE, on the theory that the
/// Turkish model spells "sübhanallah" in Latin letters the matcher understands.
/// For a person who chants in Arabic that is the wrong ear: v1.5.6 feedback from
/// a Moroccan user said only "سبحان الله" registered, never "أستغفر الله" or the
/// rest. The matcher now reads Arabic script too (dhikr_matcher.dart), so users
/// whose app language is Arabic get the Arabic recogniser, which knows these
/// phrases perfectly. Everyone else keeps the Turkish model.
///
/// [available] are the ids the recogniser reports (`SpeechToText.locales()`),
/// [systemLocaleId] the device's own locale (`SpeechToText.systemLocale()`).
String pickSttLocaleId({
  required String appLanguage,
  required List<String> available,
  String? systemLocaleId,
}) {
  String? firstOf(String language) {
    for (final id in available) {
      if (_isLanguage(id, language)) return id;
    }
    return null;
  }

  if (appLanguage == 'ar') {
    // The device's own Arabic (ar-MA for Morocco, ar-EG …) understands the
    // local accent best; otherwise Saudi Arabic as the neutral standard.
    final sys = systemLocaleId;
    if (sys != null && _isLanguage(sys, 'ar')) {
      for (final id in available) {
        if (_canon(id) == _canon(sys)) return id;
      }
    }
    for (final id in available) {
      if (_canon(id) == 'ar_sa') return id;
    }
    final ar = firstOf('ar');
    if (ar != null) return ar;
    // No Arabic recogniser on this device → fall through to Turkish.
  }

  return firstOf('tr') ?? '';
}
