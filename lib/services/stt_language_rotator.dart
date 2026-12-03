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
/// recogniser makes of them. In automatic mode, when the user has clearly
/// been speaking on one language ([minBursts] bursts over at least
/// [minMsOnLanguage]) without a single match, the next candidate is tried;
/// the first one that counts is kept, and once it has counted
/// [learnAfterReps] reps the screen remembers it for this dhikr. A language
/// the recogniser REJECTS (not supported / not installed) is skipped at once,
/// in every mode — that is never the user's intent.
///
/// When the user picked a language in the menu, it is not second-guessed:
/// after [minBursts] unmatched bursts they are only offered the menu again.
///
/// Brakes, measured on the real iOS recogniser (v1.6.0 CI experiment):
///  • TIME as well as bursts — a long dhikr makes 2-3 bursts per rep, and the
///    recogniser's first guesses are often wrong before it settles ("فراوله"
///    before "أستغفر الله"); bursts alone switched after two reps;
///  • the FIRST language gets [patientBursts] / [patientMs] when it is the
///    natural one for the app language or the one that worked before — a
///    television before the dhikr starts must not move a Turkish user;
///  • remembering needs [learnAfterReps] COUNTED reps — a weak language that
///    caught two reps by luck must not become the default.
class SttLanguageRotator {
  SttLanguageRotator({
    this.minBursts = 6,
    this.minMsOnLanguage = 12000,
    this.patientBursts = 10,
    this.patientMs = 20000,
    this.learnAfterReps = 4,
    int Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// Unmatched speech bursts before the language is considered wrong…
  final int minBursts;

  /// …and the least time it is given.
  final int minMsOnLanguage;

  /// Same two, for a first language that is expected to be right.
  final int patientBursts;
  final int patientMs;

  /// Reps counted in one language before it is worth remembering.
  final int learnAfterReps;

  final int Function() _clock;

  List<String> _candidates = const [''];
  bool _auto = true;
  bool _patientFirst = false;
  int _index = 0;
  int _startMs = 0;
  int _bursts = 0;
  bool _matchedHere = false;
  int _creditedHere = 0;
  bool _learnTaken = false;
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
    _everMatched = false;
    _switchesWithoutMatch = 0;
    _hintGiven = false;
    _resetLanguage();
  }

  void _resetLanguage() {
    _startMs = _clock();
    _bursts = 0;
    _matchedHere = false;
    _creditedHere = 0;
    _learnTaken = false;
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
    _matchedHere = true;
    _everMatched = true;
    _bursts = 0;
    _switchesWithoutMatch = 0;
  }

  /// [reps] were counted from this language's results.
  void noteCredited(int reps) {
    if (reps > 0) _creditedHere += reps;
  }

  /// Automatic mode: the user keeps speaking and this language has never
  /// produced the dhikr — time to try the next one.
  bool shouldSwitchForNoMatch() {
    if (!_auto || _matchedHere || _candidates.length <= 1) return false;
    final patient = _index == 0 && _patientFirst;
    return _bursts >= (patient ? patientBursts : minBursts) &&
        _clock() - _startMs >= (patient ? patientMs : minMsOnLanguage);
  }

  /// True exactly once per language, when it has counted enough reps to be
  /// remembered as the one that hears this user (automatic mode only).
  bool takeLearn() {
    if (!_auto || _learnTaken || _creditedHere < learnAfterReps) return false;
    _learnTaken = true;
    return true;
  }

  /// Moves to the next candidate (wrapping round). False when there is none.
  bool next() {
    if (_candidates.length <= 1) return false;
    _index = (_index + 1) % _candidates.length;
    _switchesWithoutMatch++;
    _resetLanguage();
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
