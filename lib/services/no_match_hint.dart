/// Decides when to offer "dhikr not counted? change the recognition language".
///
/// The microphone level callbacks (Engine B) hear speech-like bursts whatever
/// the recogniser makes of them. If the user has clearly been speaking
/// ([minBursts]) yet the recogniser has NEVER produced the dhikr being counted,
/// the likeliest cause is the wrong recognition language (the v1.5.6 Arabic
/// report: the Turkish recogniser mangled every phrase but one). Once the
/// recogniser has matched anything, it works for this person and the hint stays
/// away for the rest of the screen visit; it is also shown at most once.
class NoMatchHint {
  NoMatchHint({this.minBursts = 6});

  /// Speech-like bursts with no recogniser match before the hint appears.
  final int minBursts;

  int _bursts = 0;
  bool _matched = false;
  bool _shown = false;

  /// The microphone heard one speech-like burst.
  void noteBurst() => _bursts++;

  /// The recogniser produced the dhikr being counted.
  void noteMatch() => _matched = true;

  /// True exactly once, when the hint should be offered. Call after each burst.
  bool shouldShow() {
    if (_shown || _matched || _bursts < minBursts) return false;
    _shown = true;
    return true;
  }

  /// Back to a clean slate (counter reset / dhikr change).
  void reset() {
    _bursts = 0;
    _matched = false;
    _shown = false;
  }
}
