import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/stt_locale.dart';

void main() {
  const android = ['en_US', 'tr_TR', 'ar_SA', 'ar_MA', 'ar_EG', 'fr_FR'];

  test('Latin-script app languages start on the Turkish recogniser', () {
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

  test('device Arabic not offered → another listed Arabic', () {
    expect(
        pickSttLocaleId(
            appLanguage: 'ar',
            available: ['tr_TR', 'ar_AE'],
            systemLocaleId: 'ar_MA'),
        'ar_AE');
  });

  group('Android lists only OFFLINE languages (or nothing at all)', () {
    test('a language missing from the list is still asked for by tag', () {
      expect(
          pickSttLocaleId(appLanguage: 'ar', available: ['tr_TR', 'en_US']),
          'ar-SA');
      expect(pickSttLocaleId(appLanguage: 'tr', available: ['en_US']),
          'tr-TR');
    });

    test('locales() never answered → standard tags, never ""', () {
      expect(pickSttLocaleId(appLanguage: 'tr', available: []), 'tr-TR');
      expect(
          pickSttLocaleId(
              appLanguage: 'ar', available: [], systemLocaleId: 'ar-MA'),
          'ar-MA');
    });
  });

  group('iOS lists every language its recogniser has', () {
    test('a language it does not offer is skipped', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'ur',
              available: ['ar-SA', 'tr-TR', 'en-US'],
              systemLocaleId: 'ur-PK',
              availableIsComplete: true),
          ['ar-SA', 'tr-TR', '']); // no Urdu recogniser on iOS
    });
  });

  group('the order of languages tried', () {
    test('Turkish user: Turkish, Arabic, then the device default', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'tr', available: android, systemLocaleId: 'tr-TR'),
          ['tr_TR', 'ar_SA', '']);
    });

    test('English user: Turkish, Arabic, English, device default', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'en', available: android, systemLocaleId: 'en-GB'),
          ['tr_TR', 'ar_SA', 'en_US', '']);
    });

    test('Indonesian app on a German phone tries both of their languages', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'id', available: [], systemLocaleId: 'de-DE'),
          ['tr-TR', 'ar-SA', 'id-ID', 'de-DE', '']);
    });

    test('Urdu user: Arabic first, then Turkish, then Urdu', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'ur', available: [], systemLocaleId: 'ur-PK'),
          ['ar-SA', 'tr-TR', 'ur-PK', '']);
    });

    test('the language that counted last time goes first', () {
      expect(
          sttLocaleCandidates(
              appLanguage: 'tr',
              available: android,
              systemLocaleId: 'tr-TR',
              learned: 'ar_SA'),
          ['ar_SA', 'tr_TR', '']);
    });

    test('the device default is always the last resort', () {
      for (final lang in ['tr', 'en', 'ar', 'ur', 'id', 'fr']) {
        final c = sttLocaleCandidates(appLanguage: lang, available: android);
        expect(c.last, '', reason: lang);
        expect(c.where((id) => id.isEmpty), hasLength(1), reason: lang);
      }
    });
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

    test('Indonesian, English, French and Urdu can be forced too', () {
      expect(pickSttLocaleId(appLanguage: 'tr', available: [], choice: kSttIndonesian), 'id-ID');
      expect(pickSttLocaleId(appLanguage: 'tr', available: android, choice: kSttEnglish), 'en_US');
      expect(pickSttLocaleId(appLanguage: 'tr', available: android, choice: kSttFrench), 'fr_FR');
      expect(pickSttLocaleId(appLanguage: 'tr', available: [], choice: kSttUrdu), 'ur-PK');
    });

    test('a manual choice ignores what was learned', () {
      expect(
          pickSttLocaleId(
              appLanguage: 'tr',
              available: android,
              choice: kSttTurkish,
              learned: 'ar_SA'),
          'tr_TR');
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

    test('forced Arabic on an iOS device without Arabic falls back to Turkish',
        () {
      expect(
          pickSttLocaleId(
              appLanguage: 'en',
              available: ['tr-TR', 'en-US'],
              choice: kSttArabic,
              availableIsComplete: true),
          'tr-TR');
    });
  });
}
