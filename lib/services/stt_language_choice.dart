import 'package:shared_preferences/shared_preferences.dart';
import 'stt_locale.dart';

/// The user's "recognition language" setting (menu ⋮ → Recognition language).
/// [kSttAuto] unless they changed it; read when a counter opens.
///
/// In automatic mode the counter also remembers, PER DHIKR, the recogniser
/// locale that counted it for this user ([loadLearned]). Per dhikr because
/// one recogniser can hear a person's "Sübhanallah" perfectly and their
/// "Estağfirullah" not at all (measured); a language that worked for two
/// dhikr is the first guess for the ones not tried yet.
class SttLanguageChoice {
  static const _key = 'stt_language_choice';
  static const _learnedPrefix = 'stt_learned_locale_';

  /// Stored for "the device default recogniser" ('' can't be told apart
  /// from "nothing learned").
  static const _deviceDefault = 'default';

  static Future<String> load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_key);
    return v != null && kSttChoices.contains(v) ? v : kSttAuto;
  }

  static Future<void> save(String choice) async {
    if (!kSttChoices.contains(choice)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, choice);
  }

  /// The locale that counted [dhikrId] before ('' = device default), else
  /// one that counted at least two other dhikr, else null.
  static Future<String?> loadLearned(int dhikrId) async {
    final prefs = await SharedPreferences.getInstance();
    String? decode(String? v) =>
        v == null || v.isEmpty ? null : (v == _deviceDefault ? '' : v);
    final own = decode(prefs.getString('$_learnedPrefix$dhikrId'));
    if (own != null) return own;
    final votes = <String, int>{};
    for (final k in prefs.getKeys()) {
      if (!k.startsWith(_learnedPrefix)) continue;
      final v = decode(prefs.getString(k));
      if (v != null) votes[v] = (votes[v] ?? 0) + 1;
    }
    String? best;
    var most = 0;
    votes.forEach((id, n) {
      if (n > most) {
        best = id;
        most = n;
      }
    });
    return most >= 2 ? best : null;
  }

  static Future<void> saveLearned(int dhikrId, String localeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_learnedPrefix$dhikrId',
        localeId.isEmpty ? _deviceDefault : localeId);
  }

  static Future<void> clearLearned() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys().toList()) {
      if (k.startsWith(_learnedPrefix)) await prefs.remove(k);
    }
  }
}
