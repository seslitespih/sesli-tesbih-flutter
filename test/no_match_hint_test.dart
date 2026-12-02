import 'package:flutter_test/flutter_test.dart';
import 'package:sesli_tesbih/services/no_match_hint.dart';

void main() {
  test('fires once after enough speech with no recogniser match', () {
    final h = NoMatchHint(minBursts: 6);
    for (var i = 0; i < 5; i++) {
      h.noteBurst();
      expect(h.shouldShow(), isFalse, reason: 'burst ${i + 1}');
    }
    h.noteBurst();
    expect(h.shouldShow(), isTrue);
    h.noteBurst();
    expect(h.shouldShow(), isFalse, reason: 'only once');
  });

  test('never fires once the recogniser has matched the dhikr', () {
    final h = NoMatchHint(minBursts: 3)..noteMatch();
    for (var i = 0; i < 20; i++) {
      h.noteBurst();
    }
    expect(h.shouldShow(), isFalse);
  });

  test('a match before the threshold cancels it', () {
    final h = NoMatchHint(minBursts: 4);
    h.noteBurst();
    h.noteBurst();
    h.noteMatch();
    h.noteBurst();
    h.noteBurst();
    expect(h.shouldShow(), isFalse);
  });

  test('reset starts over', () {
    final h = NoMatchHint(minBursts: 2);
    h.noteBurst();
    h.noteBurst();
    expect(h.shouldShow(), isTrue);
    h.reset();
    h.noteBurst();
    expect(h.shouldShow(), isFalse);
    h.noteBurst();
    expect(h.shouldShow(), isTrue);
  });
}
