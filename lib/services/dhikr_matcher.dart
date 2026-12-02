/// Pure-Dart keyword matching for "Engine A" (speech-to-text results).
/// Extracted so it can be unit-tested (see test/dhikr_matcher_test.dart).
library;

// Arabic-script clean-up, applied after the Latin folding below.
//  • tashkeel / Quranic marks / tatweel carry no letters → dropped
//  • every alef form is one letter, alef maqsura is a ya, ta marbuta a ha
//  • Persian/Urdu variants of kaf, ya and ha fold onto the Arabic ones, so an
//    Urdu keyboard and an Arabic recogniser meet in the same alphabet
final RegExp _arabicMarks =
    RegExp(r'[ؐ-ًؚ-ٰٟۖ-ۭـء]');
final RegExp _alefForms = RegExp(r'[آأإٱ]');
final RegExp _notLetter = RegExp(r'[^a-zآ-ي]');

/// Normalise a string to the letters we match on: Latin → plain ASCII, Arabic
/// script → bare Arabic letters. Spaces, digits and punctuation are removed
/// too, so fragments match across word boundaries: "sub sub sub" →
/// "subsubsub", "سبحان الله" → "سبحانالله".
String normalizeDhikrText(String s) {
  return s
      .toLowerCase()
      .replaceAll('â', 'a').replaceAll('î', 'i').replaceAll('û', 'u')
      .replaceAll('ê', 'e').replaceAll('ā', 'a').replaceAll('ī', 'i')
      .replaceAll('ū', 'u').replaceAll('ğ', 'g').replaceAll('ı', 'i')
      .replaceAll('ü', 'u').replaceAll('ö', 'o').replaceAll('ş', 's')
      .replaceAll('ç', 'c')
      // Arabic ligature "ﷲ" (Allah) → its letters
      .replaceAll('ﷲ', 'الله')
      .replaceAll(_arabicMarks, '')
      .replaceAll(_alefForms, 'ا')
      .replaceAll('ى', 'ي') // ى → ي
      .replaceAll('ی', 'ي') // ی (Persian/Urdu ya) → ي
      .replaceAll('ئ', 'ي') // ئ → ي
      .replaceAll('ؤ', 'و') // ؤ → و
      .replaceAll('ة', 'ه') // ة → ه
      .replaceAll('ہ', 'ه') // ہ → ه
      .replaceAll('ھ', 'ه') // ھ → ه
      .replaceAll('ە', 'ه') // ە → ه
      .replaceAll('ک', 'ك') // ک → ك
      .replaceAll(_notLetter, '');
}

/// Count occurrences: try all keywords, return the maximum found.
int countDhikrOccurrences(String rawText, List<String> keywords) {
  final text = normalizeDhikrText(rawText);
  int maxCount = 0;
  for (final keyword in keywords) {
    final kw = normalizeDhikrText(keyword);
    if (kw.isEmpty) continue;
    var n = 0, pos = 0;
    while (true) {
      final found = text.indexOf(kw, pos);
      if (found == -1) break;
      n++;
      pos = found + kw.length;
    }
    if (n > maxCount) maxCount = n;
  }
  return maxCount;
}
