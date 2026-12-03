/// Picks the recogniser language the counter listens in, and changes it when
/// the current one cannot hear this user.
///
/// WHY THIS EXISTS ("sesi algılamıyor" / "only Subhanallah is counted")
/// -------------------------------------------------------------------
/// Which recogniser understands a dhikr depends on the PERSON: a Turkish
/// speaker is heard best by the Turkish model, an Arab by the Arabic one; an
/// Indonesian, English or French speaker by whichever happens to spell their
/// pronunciation in a way the matcher knows. A fixed choice is wrong for
/// somebody, and that somebody sees a counter that never moves.
///
/// The microphone level callbacks hear speech-like bursts whatever the
/// recogniser makes of them. In automatic mode, when [minBursts] bursts go by
/// on one language without a single match, the next candidate is tried; the
/// first one that produces the dhikr is kept (and the screen remembers it
/// for next time). A language the recogniser REJECTS (not supported / not
/// installed) is skipped at once, in every mode — that is never the user's
/// intent.
///
/// When the user picked a language in the menu, it is not second-guessed:
/// after [minBursts] unmatched bursts they are only offered the menu again.
///
/// Two brakes keep it from leaving a language that is right for the user:
///  • the FIRST language gets [patientBursts] when it is the natural one for
///    the app language (Turkish for Turkish users, Arabic for Arabic and Urdu)
///    or the one that worked last time — a television or a chat before the
///    dhikr starts must not push a Turkish user onto another recogniser;
///  • a language is remembered for next time only after [learnAfterMatches]
///    matches, never on a single lucky hit.
class SttLanguageRotator {
  SttLanguageRotator({
    this.minBursts = 6,
    this.patientBursts = 10,
    this.learnAfterMatches = 3,
  });

  /// Unmatched speech bursts before the language is considered wrong.
  final int minBursts;

  /// Same, for a first language that is expected to be right.
  final int patientBursts;

  /// Matches in one language before it is worth remembering.
  final int learnAfterMatches;

  bool _patientFirst = false;
  int _matchesHere = 0;
  bool _learnTaken = false;

  List<String> _candidates = const [''];
  bool _auto = true;
  int _index = 0;
  int _bursts = 0;
  bool _matchedHere = false;
  bool _everMatched = false;
  int _switchesWithoutMatch = 0;
  bool _hintGiven = false;

  /// Starts over with a new candidate list (screen opened, menu changed).
  void configure(List<String> candidates,
      {required bool auto, bool patientFirst = false}) {
    _candidates = candidates.isEmpty ? const [''] : List.of(candidates);
    _auto = auto;
    _patientFirst = patientFirst;
    _index = 0;
    _matchesHere = 0;
    _learnTaken = false;
    _bursts = 0;
    _matchedHere = false;
    _everMatched = false;
    _switchesWithoutMatch = 0;
    _hintGiven = false;
  }

  List<String> get candidates => List.unmodifiable(_candidates);
  bool get auto => _auto;

  /// Recogniser locale id to listen in now ('' = device default).
  String get current => _candidates[_index];

  /// The current language has produced the dhikr at least once.
  bool get matchedHere => _matchedHere;

  /// The microphone heard one speech-like burst.
  void noteBurst() => _bursts++;

  /// The recogniser produced the dhikr.
  void noteMatch() {
    _matchesHere++;
    _matchedHere = true;
    _everMatched = true;
    _bursts = 0;
    _switchesWithoutMatch = 0;
  }

  /// Automatic mode: the user keeps speaking and this language has never
  /// produced the dhikr — time to try the next one.
  bool shouldSwitchForNoMatch() =>
      _auto &&
      !_matchedHere &&
      _candidates.length > 1 &&
      _bursts >= (_index == 0 && _patientFirst ? patientBursts : minBursts);

  /// True exactly once per language, when it has matched often enough to be
  /// remembered as the one that hears this user (automatic mode only).
  bool takeLearn() {
    if (!_auto || _learnTaken || _matchesHere < learnAfterMatches) return false;
    _learnTaken = true;
    return true;
  }

  /// Moves to the next candidate (wrapping round). False when there is none.
  bool next() {
    if (_candidates.length <= 1) return false;
    _index = (_index + 1) % _candidates.length;
    _bursts = 0;
    _matchedHere = false;
    _matchesHere = 0;
    _learnTaken = false;
    _switchesWithoutMatch++;
    return true;
  }

  /// True exactly once per screen, when the user should be pointed at the
  /// language menu: automatic mode went round every candidate without a
  /// match; a manual choice heard [minBursts] bursts without one.
  bool takeHint() {
    if (_hintGiven || _everMatched) return false;
    final due = _auto
        ? _switchesWithoutMatch >= _candidates.length
        : _bursts >= minBursts;
    if (!due) return false;
    _hintGiven = true;
    return true;
  }
}
