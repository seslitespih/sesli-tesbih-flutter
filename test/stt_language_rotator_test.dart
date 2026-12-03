import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/stt_language_rotator.dart';

void main() {
  var now = 0;
  int clock() => now;

  SttLanguageRotator make({bool auto = true, bool patientFirst = false,
          List<String> c = const ['tr-TR', 'ar-SA', '']}) =>
      SttLanguageRotator(
          minBursts: 6,
          minMsOnLanguage: 12000,
          patientBursts: 10,
          patientMs: 20000,
          learnAfterReps: 4,
          clock: clock)
        ..configure(c, auto: auto, patientFirst: patientFirst);

  void bursts(SttLanguageRotator r, int n) {
    for (var i = 0; i < n; i++) {
      r.noteBurst();
    }
  }

  setUp(() => now = 1000000);

  test('starts in the first candidate', () {
    expect(make().current, 'tr-TR');
  });

  test('switches only after enough speech AND enough time', () {
    final r = make();
    bursts(r, 6);
    now += 7000;
    expect(r.shouldSwitchForNoMatch(), isFalse,
        reason: 'a long dhikr makes 6 bursts in two reps; the recogniser '
            'needs time to settle');
    now += 5000;
    expect(r.shouldSwitchForNoMatch(), isTrue);
    expect(r.next(), isTrue);
    expect(r.current, 'ar-SA');
    expect(r.shouldSwitchForNoMatch(), isFalse, reason: 'fresh start');
  });

  test('time alone (silence) never switches', () {
    final r = make();
    now += 600000;
    bursts(r, 5);
    expect(r.shouldSwitchForNoMatch(), isFalse);
  });

  test('a language that counted once is kept, however long it goes on', () {
    final r = make();
    r.noteMatch();
    bursts(r, 50);
    now += 60000;
    expect(r.shouldSwitchForNoMatch(), isFalse);
    expect(r.current, 'tr-TR');
  });

  test('a natural first language gets more patience', () {
    final r = make(patientFirst: true);
    bursts(r, 9);
    now += 30000;
    expect(r.shouldSwitchForNoMatch(), isFalse);
    r.noteBurst();
    now -= 15000; // 10 bursts but only 15 s
    expect(r.shouldSwitchForNoMatch(), isFalse);
    now += 5000;
    expect(r.shouldSwitchForNoMatch(), isTrue);
    r.next();
    bursts(r, 6);
    now += 12000;
    expect(r.shouldSwitchForNoMatch(), isTrue,
        reason: 'the fallbacks get the normal threshold');
  });

  test('wraps round after the last candidate', () {
    final r = make();
    r
      ..next()
      ..next();
    expect(r.current, '');
    r.next();
    expect(r.current, 'tr-TR');
  });

  test('a manual choice is never switched for lack of matches', () {
    final r = make(auto: false, c: ['ar-SA', 'tr-TR', '']);
    bursts(r, 30);
    now += 60000;
    expect(r.shouldSwitchForNoMatch(), isFalse);
    // …but a language the recogniser rejects is still skipped
    expect(r.next(), isTrue);
    expect(r.current, 'tr-TR');
  });

  test('manual choice: the menu is offered once after unmatched speech', () {
    final r = make(auto: false, c: ['ar-SA', '']);
    bursts(r, 5);
    expect(r.takeHint(), isFalse);
    r.noteBurst();
    expect(r.takeHint(), isTrue);
    bursts(r, 10);
    expect(r.takeHint(), isFalse);
  });

  test('auto: the menu is offered only after every language failed', () {
    final r = make();
    for (var i = 0; i < 2; i++) {
      expect(r.takeHint(), isFalse);
      r.next();
    }
    expect(r.takeHint(), isFalse);
    r.next(); // back to the first: a full round without a match
    expect(r.takeHint(), isTrue);
  });

  test('no hint once anything matched', () {
    final r = make();
    r.noteMatch();
    r
      ..next()
      ..next()
      ..next();
    expect(r.takeHint(), isFalse);
  });

  test('a single candidate cannot rotate', () {
    final r = make(c: ['']);
    bursts(r, 20);
    now += 60000;
    expect(r.shouldSwitchForNoMatch(), isFalse);
    expect(r.next(), isFalse);
  });

  test('a language is remembered only after enough COUNTED reps', () {
    final r = make();
    r.noteMatch();
    r.noteCredited(1);
    r.noteMatch();
    r.noteCredited(2);
    expect(r.takeLearn(), isFalse,
        reason: 'matched results are not reps; 3 reps are not enough');
    r.noteCredited(1);
    expect(r.takeLearn(), isTrue);
    r.noteCredited(5);
    expect(r.takeLearn(), isFalse, reason: 'once per language');
  });

  test('switching language starts the rep count over', () {
    final r = make();
    r.noteCredited(3);
    r.next();
    r.noteCredited(1);
    expect(r.takeLearn(), isFalse);
  });

  test('a manual choice is never "learned"', () {
    final r = make(auto: false, c: ['ar-SA', '']);
    r.noteCredited(10);
    expect(r.takeLearn(), isFalse);
  });
}
