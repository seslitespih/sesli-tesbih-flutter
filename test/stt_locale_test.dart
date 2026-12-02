import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/stt_locale.dart';

void main() {
  const android = ['en_US', 'tr_TR', 'ar_SA', 'ar_MA', 'ar_EG', 'fr_FR'];

  test('non-Arabic app languages keep the Turkish recogniser', () {
    for (final lang in ['tr', 'en', 'id', 'ur', 'fr']) {
      expect(
          pickSttLocaleId(appLanguage: lang, available: android,
              systemLocaleId: 'ar_MA'),
          'tr_TR',
          reason: lang);
    }
  });

  test('Arabic app language → the device\'s own Arabic (Moroccan user)', () {
    expect(
        pickSttLocaleId(
            appLanguage: 'ar', available: android, systemLocaleId: 'ar_MA'),
        'ar_MA');
    // iOS-style separator on the system side, Android-style in the list
    expect(
        pickSttLocaleId(
            appLanguage: 'ar', available: android, systemLocaleId: 'ar-EG'),
        'ar_EG');
  });

  test('Arabic app on a non-Arabic phone → Saudi Arabic', () {
    expect(
        pickSttLocaleId(
            appLanguage: 'ar', available: android, systemLocaleId: 'fr_FR'),
        'ar_SA');
    expect(pickSttLocaleId(appLanguage: 'ar', available: android), 'ar_SA');
  });

  test('device Arabic not offered → another Arabic, never nothing', () {
    expect(
        pickSttLocaleId(
            appLanguage: 'ar',
            available: ['tr_TR', 'ar_AE'],
            systemLocaleId: 'ar_MA'),
        'ar_AE');
  });

  test('no Arabic recogniser at all → Turkish, then device default', () {
    expect(
        pickSttLocaleId(appLanguage: 'ar', available: ['tr_TR', 'en_US']),
        'tr_TR');
    expect(pickSttLocaleId(appLanguage: 'ar', available: ['en_US']), '');
    expect(pickSttLocaleId(appLanguage: 'tr', available: []), '');
  });
}
