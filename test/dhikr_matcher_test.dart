import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/dhikr_matcher.dart';
import 'package:sesli_tesbih/data/dhikr_data.dart';

void main() {
  List<String> kw(int id) =>
      kDhikrList.firstWhere((d) => d.id == id).keywords;

  group('normalizeDhikrText', () {
    test('collapses Turkish diacritics and strips non-letters', () {
      expect(normalizeDhikrText('Sübhânallah!'), 'subhanallah');
      expect(normalizeDhikrText('sub sub sub'), 'subsubsub');
      expect(normalizeDhikrText('ALLAH, Allah. allah'), 'allahallahallah');
    });
  });

  group('countDhikrOccurrences — fast/partial speech cases', () {
    test('"allah allah allah" counts 3 (Allah dhikr)', () {
      expect(countDhikrOccurrences('allah allah allah', kw(7)), 3);
    });

    test('run-together "allahallahallah" still counts 3', () {
      expect(countDhikrOccurrences('allahallahallah', kw(7)), 3);
    });

    test('"sub sub sub" counts 3 via fragment keyword (Sübhanallah)', () {
      expect(countDhikrOccurrences('sub sub sub', kw(1)), 3);
    });

    test('mixed STT transcriptions of Sübhanallah count together', () {
      expect(
        countDhikrOccurrences(
            'sübhanallah suphanallah süphanallah', kw(1)),
        3,
      );
    });

    test('single "sübhanallah" counts exactly 1 (no double count)', () {
      expect(countDhikrOccurrences('sübhanallah', kw(1)), 1);
    });

    test('"elhamdülillah elhamdülillah" counts 2', () {
      expect(
          countDhikrOccurrences('elhamdülillah elhamdülillah', kw(2)), 2);
    });

    test('unrelated speech counts 0', () {
      expect(countDhikrOccurrences('bugün hava çok güzel', kw(1)), 0);
      expect(countDhikrOccurrences('merhaba nasılsın', kw(7)), 0);
    });
  });

  // Real iOS recogniser output (iOS 26 simulator, synthetic Turkish speech):
  // some reps come back as just "allah" — the "subhan" is lost — so counting
  // only full "subhanallah" under-counted by ~2 of 10.
  group('Sübhanallah — reps the recogniser shortened to "allah"', () {
    test('real transcript tail: 3 full + 3 "allah" + 1 full = 7 reps', () {
      expect(
        countDhikrOccurrences(
            'subhanallah subhanallah subhanallah allah allah allah suphanallah',
            kw(1)),
        7,
      );
    });

    test('run-together form, as the screen sees it after normalising', () {
      expect(
          countDhikrOccurrences(
              'subhanallahsubhanallahallahallahallahsuphanallah', kw(1)),
          6);
    });

    test('a full "subhanallah" is still exactly one rep, not two', () {
      expect(countDhikrOccurrences('subhanallah', kw(1)), 1);
      expect(countDhikrOccurrences('subhanallah subhanallah', kw(1)), 2);
    });

    test('Elhamdülillah / Bismillah never look like Sübhanallah reps', () {
      expect(countDhikrOccurrences('elhamdülillah elhamdülillah', kw(1)), 0);
      expect(countDhikrOccurrences('bismillahirrahmanirrahim', kw(1)), 0);
    });

    test('ordinary talk still counts 0', () {
      expect(
          countDhikrOccurrences(
              'merhaba bugün hava çok güzel yarın akşam toplantıya gelecek misin',
              kw(1)),
          0);
    });
  });

  // v1.5.6 feedback (Morocco, app in Arabic): only "سبحان الله" counted, never
  // "أستغفر الله" or the other dhikr. The matcher stripped every non-Latin
  // letter, so an Arabic-script transcript normalised to "" and matched nothing.
  group('Arabic-script transcripts (Arabic recogniser)', () {
    int n(int id, String text) => countDhikrOccurrences(text, kw(id));

    test('normalisation keeps Arabic letters, drops harakat/alef variants', () {
      expect(normalizeDhikrText('أَسْتَغْفِرُ اللَّهَ'), 'استغفرالله');
      expect(normalizeDhikrText('أستغفر الله'), 'استغفرالله');
      expect(normalizeDhikrText('استغفر الله'), 'استغفرالله');
      expect(normalizeDhikrText('سُبْحَانَ اللَّهِ'), 'سبحانالله');
      expect(normalizeDhikrText('ﷲ'), 'الله');
      // Latin and Arabic in one string both survive
      expect(normalizeDhikrText('Allah الله!'), 'allahالله');
    });

    test('Astaghfirullah — the reported failure', () {
      expect(n(5, 'أستغفر الله'), 1);
      expect(n(5, 'أستغفر الله أستغفر الله أستغفر الله'), 3);
      expect(n(5, 'استغفر الله استغفر الله'), 2); // plain alef
      expect(n(5, 'أَسْتَغْفِرُ اللَّهَ أَسْتَغْفِرُ اللَّهَ'), 2); // harakat
      expect(n(5, 'أستغفرالله أستغفرالله'), 2); // run together
    });

    test('every other dhikr counts its own phrase', () {
      expect(n(1, 'سبحان الله سبحان الله'), 2);
      expect(n(2, 'الحمد لله الحمد لله الحمد لله'), 3);
      expect(n(3, 'الله أكبر الله أكبر'), 2);
      expect(n(3, 'الله اكبر الله اكبر'), 2);
      expect(n(4, 'لا إله إلا الله لا إله إلا الله'), 2);
      expect(n(4, 'لا اله الا الله'), 1);
      expect(n(7, 'الله الله الله'), 3);
      expect(n(8, 'حسبنا الله ونعم الوكيل حسبنا الله ونعم الوكيل'), 2);
      expect(n(11, 'بسم الله الرحمن الرحيم'), 1);
      expect(n(12, 'لا حول ولا قوة إلا بالله لا حول ولا قوة إلا بالله'), 2);
      expect(n(14, 'حسبي الله لا إله إلا هو عليه توكلت'), 1);
      expect(n(15, 'يا لطيف يا لطيف'), 2);
      expect(n(16, 'يا رحمن يا رحيم يا رحمن يا رحيم'), 2);
      expect(n(17, 'أستغفر الله وأتوب إليه'), 1);
      expect(n(18, 'سبحان الله وبحمده سبحان الله وبحمده'), 2);
      expect(n(22, 'قل هو الله أحد قل هو الله أحد'), 2);
    });

    test('a dhikr is not counted for a different dhikr being said', () {
      expect(n(5, 'سبحان الله'), 0);
      expect(n(5, 'الحمد لله'), 0);
      expect(n(5, 'الله أكبر'), 0);
      expect(n(1, 'أستغفر الله'), 0);
      expect(n(1, 'الحمد لله'), 0);
      expect(n(2, 'سبحان الله'), 0);
      expect(n(3, 'سبحان الله'), 0);
      expect(n(3, 'أستغفر الله'), 0);
    });

    test('ordinary Arabic talk counts 0 for the specific dhikr', () {
      const talk = 'مرحبا كيف حالك اليوم الطقس جميل';
      for (final id in [1, 2, 3, 4, 5, 8, 11, 12, 15, 16, 22]) {
        expect(n(id, talk), 0, reason: 'dhikr $id');
      }
    });

    test('every Arabic-script dhikr text counts exactly once per rep', () {
      final arabic = RegExp(r'[ء-ي]');
      for (final d in kDhikrList.where((d) => arabic.hasMatch(d.arabicText))) {
        expect(countDhikrOccurrences(d.arabicText, d.keywords), 1,
            reason: '${d.nameEn}: "${d.arabicText}" ×1');
        final three = '${d.arabicText} ${d.arabicText} ${d.arabicText}';
        expect(countDhikrOccurrences(three, d.keywords), 3,
            reason: '${d.nameEn}: ×3');
      }
    });

    test('non-native spellings of Subhanallah the recogniser really wrote', () {
      // iOS ar-SA recogniser, English-accented "Subhanallah" (CI experiment)
      expect(n(1, 'سببهان الله سببهان الله سببهان الله'), 3);
      expect(n(1, 'سبهان الله'), 1);
    });

    test('Latin keywords still work, Arabic ones do not leak into Latin', () {
      expect(n(5, 'estağfirullah estağfirullah'), 2);
      expect(n(5, 'astağfirulla astafirulla'), 2);
      expect(n(5, 'bugün hava çok güzel'), 0);
    });
  });

  group('other recognisers spell the same dhikr their own way', () {
    int n(int id, String text) => countDhikrOccurrences(text, kw(id));

    test('English / Indonesian / French spellings count', () {
      expect(n(5, 'astaghfirou allah astaghfirou allah'), 2);
      expect(n(4, 'laa ilaaha illallaah'), 1);
      expect(n(12, 'la hawla wa la quwwata illa billah'), 1);
      expect(n(12, 'laa haula walaa quwwata illaa billaah'), 1);
      expect(n(22, 'qul huwa allahu ahad'), 1);
      expect(n(17, 'astaghfirullah wa atubu ilayh'), 1);
      expect(n(6, 'allahumma salli ala muhammad'), 1);
      expect(n(9, 'subhana rabbiyal adzim'), 1);
      expect(n(8, 'hasbunallah wa nimal wakil'), 1);
      expect(n(2, 'al hamdou lillah'), 1);
      expect(n(3, 'allahou akbar allahou akbar'), 2);
    });

    test('sound-alike folding unifies the spellings', () {
      expect(foldDhikrSound('astaghfirullah'), foldDhikrSound('estagfirullah'));
      expect(foldDhikrSound('kulhuvallahu'), foldDhikrSound('qulhuwallahu'));
      expect(foldDhikrSound('laailaahaillallaah'), foldDhikrSound('lailahaillallah'));
      expect(foldDhikrSound('سبحان الله'), 'سبحان اله');
    });

    test('the fallback never changes text that already counts', () {
      expect(n(1, 'sübhanallah sübhanallah sübhanallah'), 3);
      expect(n(7, 'allah allah'), 2);
    });

    test('ordinary talk in any language still counts nothing', () {
      for (final talk in [
        'what is the weather like today',
        'je vais au marché demain matin',
        'saya mau pergi ke pasar besok',
        'bugün hava çok güzel',
      ]) {
        for (final id in [1, 2, 3, 4, 5, 8, 12, 17, 22]) {
          expect(n(id, talk), 0, reason: 'dhikr $id: "$talk"');
        }
      }
    });
  });
}
