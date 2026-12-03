import 'package:shared_preferences/shared_preferences.dart';
import 'stt_locale.dart';

/// The user's "recognition language" setting (menu ⋮ → Recognition language).
/// [kSttAuto] unless they changed it; read when a counter opens.
///
/// In automatic mode the counter also remembers the recogniser locale that
/// last produced a dhikr for this user ([loadLearned]), so the next counter
/// starts in the language that is known to work for them.
class SttLanguageChoice {
  static const _key = 'stt_language_choice';
  static const _learnedKey = 'stt_learned_locale';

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

  static Future<String?> loadLearned() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_learnedKey);
    return v == null || v.isEmpty ? null : v;
  }

  static Future<void> saveLearned(String localeId) async {
    final prefs = await SharedPreferences.getInstance();
    if (localeId.isEmpty) {
      await prefs.remove(_learnedKey);
    } else {
      await prefs.setString(_learnedKey, localeId);
    }
  }
}
