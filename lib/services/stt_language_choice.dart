import 'package:shared_preferences/shared_preferences.dart';
import 'stt_locale.dart';

/// The user's "recognition language" setting (menu ⋮ → Recognition language).
/// [kSttAuto] unless they changed it; read when a counter opens.
class SttLanguageChoice {
  static const _key = 'stt_language_choice';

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
}
