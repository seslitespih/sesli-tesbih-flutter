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

/// Sound-alike folding of an already [normalizeDhikrText]-ed Latin string, so
/// the spellings different recognisers use for the same Arabic sound meet:
///   Turkish  "estağfirullah" · "ekber"   · "kulhuvallah" · "ve"
///   English  "astaghfirullah" · "akbar"  · "qul huwa allah" · "wa"
///   French   "astaghfirou"  · "soubhana" · Indonesian "laa ilaaha", "adzim"
/// e→a and o→u erase the vowel colour the languages disagree on; gh/kh/q/w/
/// dh/dz map to one consonant each; doubled letters collapse ("illallah" =
/// "ilalah"). Arabic-script text passes through unchanged.
String foldDhikrSound(String normalized) {
  var s = normalized
      .replaceAll('ou', 'u')
      .replaceAll('gh', 'g')
      .replaceAll('kh', 'h')
      .replaceAll('dh', 'z')
      .replaceAll('dz', 'z')
      .replaceAll('q', 'k')
      .replaceAll('w', 'v')
      .replaceAll('e', 'a')
      .replaceAll('o', 'u');
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && s.codeUnitAt(i) == s.codeUnitAt(i - 1)) continue;
    b.writeCharCode(s.codeUnitAt(i));
  }
  return b.toString();
}

/// Folded keywords shorter than this are too unspecific for the sound-alike
/// pass ("ala", "sub" would match almost any speech).
const int _minFoldedKeyword = 5;

int _occurrences(String text, String kw) {
  var n = 0, pos = 0;
  while (true) {
    final found = text.indexOf(kw, pos);
    if (found == -1) break;
    n++;
    pos = found + kw.length;
  }
  return n;
}

/// Count occurrences: try all keywords, return the maximum found.
///
/// Exact spelling first — that is what every measured case relies on. Only
/// when it finds nothing does a sound-alike pass ([foldDhikrSound]) run, so a
/// recogniser in another language that spells the dhikr its own way
/// ("astaghfirou allah", "laa ilaaha illallaah") is still counted, while text
/// that already counts is never counted differently.
int countDhikrOccurrences(String rawText, List<String> keywords) {
  final text = normalizeDhikrText(rawText);
  if (text.isEmpty) return 0;
  int maxCount = 0;
  for (final keyword in keywords) {
    final kw = normalizeDhikrText(keyword);
    if (kw.isEmpty) continue;
    final n = _occurrences(text, kw);
    if (n > maxCount) maxCount = n;
  }
  if (maxCount > 0) return maxCount;

  final folded = foldDhikrSound(text);
  for (final keyword in keywords) {
    final kw = foldDhikrSound(normalizeDhikrText(keyword));
    if (kw.length < _minFoldedKeyword) continue;
    final n = _occurrences(folded, kw);
    if (n > maxCount) maxCount = n;
  }
  return maxCount;
}
