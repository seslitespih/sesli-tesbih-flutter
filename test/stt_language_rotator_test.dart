import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/stt_language_rotator.dart';

void main() {
  SttLanguageRotator auto3() => SttLanguageRotator(minBursts: 6)
    ..configure(['tr-TR', 'ar-SA', ''], auto: true);

  void bursts(SttLanguageRotator r, int n) {
    for (var i = 0; i < n; i++) {
      r.noteBurst();
    }
  }

  test('starts in the first candidate', () {
    expect(auto3().current, 'tr-TR');
  });

  test('speech without a single match moves to the next language', () {
    final r = auto3();
    bursts(r, 5);
    expect(r.shouldSwitchForNoMatch(), isFalse);
    r.noteBurst();
    expect(r.shouldSwitchForNoMatch(), isTrue);
    expect(r.next(), isTrue);
    expect(r.current, 'ar-SA');
    // fresh count in the new language
    expect(r.shouldSwitchForNoMatch(), isFalse);
  });

  test('a language that counted once is kept, however long the silence', () {
    final r = auto3();
    r.noteMatch();
    bursts(r, 50);
    expect(r.shouldSwitchForNoMatch(), isFalse);
    expect(r.current, 'tr-TR');
  });

  test('wraps round after the last candidate', () {
    final r = auto3();
    r
      ..next()
      ..next();
    expect(r.current, '');
    r.next();
    expect(r.current, 'tr-TR');
  });

  test('a manual choice is never switched for lack of matches', () {
    final r = SttLanguageRotator(minBursts: 6)
      ..configure(['ar-SA', 'tr-TR', ''], auto: false);
    bursts(r, 30);
    expect(r.shouldSwitchForNoMatch(), isFalse);
    // …but a language the recogniser rejects is still skipped
    expect(r.next(), isTrue);
    expect(r.current, 'tr-TR');
  });

  test('manual choice: the menu is offered once after unmatched speech', () {
    final r = SttLanguageRotator(minBursts: 6)
      ..configure(['ar-SA', ''], auto: false);
    bursts(r, 5);
    expect(r.takeHint(), isFalse);
    r.noteBurst();
    expect(r.takeHint(), isTrue);
    bursts(r, 10);
    expect(r.takeHint(), isFalse);
  });

  test('auto: the menu is offered only after every language failed', () {
    final r = auto3();
    for (var i = 0; i < 2; i++) {
      bursts(r, 6);
      expect(r.takeHint(), isFalse);
      r.next();
    }
    bursts(r, 6);
    expect(r.takeHint(), isFalse);
    r.next(); // back to the first: a full round without a match
    expect(r.takeHint(), isTrue);
  });

  test('no hint once anything matched', () {
    final r = auto3();
    r.noteMatch();
    r
      ..next()
      ..next()
      ..next();
    bursts(r, 20);
    expect(r.takeHint(), isFalse);
  });

  test('a single candidate cannot rotate', () {
    final r = SttLanguageRotator()..configure([''], auto: true);
    bursts(r, 20);
    expect(r.shouldSwitchForNoMatch(), isFalse);
    expect(r.next(), isFalse);
  });

  test('a natural first language gets more patience than a guess', () {
    final r = SttLanguageRotator(minBursts: 6, patientBursts: 10)
      ..configure(['tr-TR', 'ar-SA', ''], auto: true, patientFirst: true);
    bursts(r, 9);
    expect(r.shouldSwitchForNoMatch(), isFalse,
        reason: 'TV / chatter before the dhikr must not move a Turkish user');
    r.noteBurst();
    expect(r.shouldSwitchForNoMatch(), isTrue);
    r.next();
    bursts(r, 6);
    expect(r.shouldSwitchForNoMatch(), isTrue,
        reason: 'the fallbacks get the normal threshold');
  });

  test('a language is remembered only after a few matches', () {
    final r = auto3();
    r.noteMatch();
    expect(r.takeLearn(), isFalse);
    r.noteMatch();
    expect(r.takeLearn(), isFalse);
    r.noteMatch();
    expect(r.takeLearn(), isTrue);
    r.noteMatch();
    expect(r.takeLearn(), isFalse, reason: 'once per language');
  });

  test('a manual choice is never "learned"', () {
    final r = SttLanguageRotator()..configure(['ar-SA', ''], auto: false);
    for (var i = 0; i < 5; i++) {
      r.noteMatch();
    }
    expect(r.takeLearn(), isFalse);
  });
}
