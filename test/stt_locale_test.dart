import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/stt_locale.dart';

void main() {
  const android = ['en_US', 'tr_TR', 'ar_SA', 'ar_MA', 'ar_EG', 'fr_FR'];

  test('Latin-script app languages keep the Turkish recogniser', () {
    for (final lang in ['tr', 'en', 'id', 'fr']) {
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

  test('Urdu follows Arabic: same script, Arabic dhikr', () {
    expect(pickSttLocaleId(appLanguage: 'ur', available: android), 'ar_SA');
    // …and an Urdu phone (ur_PK) is not mistaken for an Arabic one
    expect(
        pickSttLocaleId(
            appLanguage: 'ur', available: android, systemLocaleId: 'ur_PK'),
        'ar_SA');
  });

  group('a choice made in the menu overrides the app language', () {
    test('Arabic forced for English / French / Indonesian users', () {
      for (final lang in ['en', 'fr', 'id', 'tr']) {
        expect(
            pickSttLocaleId(
                appLanguage: lang, available: android, choice: kSttArabic),
            'ar_SA',
            reason: lang);
      }
      expect(
          pickSttLocaleId(
              appLanguage: 'fr',
              available: android,
              systemLocaleId: 'ar_MA',
              choice: kSttArabic),
          'ar_MA');
    });

    test('Turkish forced for Arabic / Urdu users', () {
      for (final lang in ['ar', 'ur']) {
        expect(
            pickSttLocaleId(
                appLanguage: lang,
                available: android,
                systemLocaleId: 'ar_MA',
                choice: kSttTurkish),
            'tr_TR',
            reason: lang);
      }
    });

    test('auto behaves like no choice at all', () {
      for (final lang in ['tr', 'en', 'ar', 'ur', 'id', 'fr']) {
        expect(
            pickSttLocaleId(
                appLanguage: lang, available: android, choice: kSttAuto),
            pickSttLocaleId(appLanguage: lang, available: android),
            reason: lang);
      }
    });

    test('forced Arabic on a phone without Arabic falls back to Turkish', () {
      expect(
          pickSttLocaleId(
              appLanguage: 'en',
              available: ['tr_TR', 'en_US'],
              choice: kSttArabic),
          'tr_TR');
    });
  });
}
