import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sesli_tesbih/services/stt_language_choice.dart';
import 'package:sesli_tesbih/services/stt_locale.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing learned yet', () async {
    expect(await SttLanguageChoice.loadLearned(1), isNull);
  });

  test('learned per dhikr: one dhikr does not decide another', () async {
    await SttLanguageChoice.saveLearned(5, 'ar-SA');
    expect(await SttLanguageChoice.loadLearned(5), 'ar-SA');
    expect(await SttLanguageChoice.loadLearned(1), isNull,
        reason: 'Arabic counting Estağfirullah says nothing about Sübhanallah');
  });

  test('a language that counted two dhikr is the first guess elsewhere',
      () async {
    await SttLanguageChoice.saveLearned(5, 'ar-SA');
    await SttLanguageChoice.saveLearned(2, 'ar-SA');
    await SttLanguageChoice.saveLearned(1, 'tr-TR');
    expect(await SttLanguageChoice.loadLearned(4), 'ar-SA');
    expect(await SttLanguageChoice.loadLearned(1), 'tr-TR',
        reason: 'the dhikr\'s own result wins');
  });

  test('the device default can be learned and is put first', () async {
    await SttLanguageChoice.saveLearned(3, '');
    final learned = await SttLanguageChoice.loadLearned(3);
    expect(learned, '');
    final c = sttLocaleCandidates(
        appLanguage: 'en', available: const [], learned: learned);
    expect(c.first, '');
    expect(c.where((id) => id.isEmpty), hasLength(1));
  });

  test('clearLearned forgets everything learned, not the menu choice',
      () async {
    await SttLanguageChoice.save(kSttArabic);
    await SttLanguageChoice.saveLearned(5, 'ar-SA');
    await SttLanguageChoice.clearLearned();
    expect(await SttLanguageChoice.loadLearned(5), isNull);
    expect(await SttLanguageChoice.load(), kSttArabic);
  });
}
