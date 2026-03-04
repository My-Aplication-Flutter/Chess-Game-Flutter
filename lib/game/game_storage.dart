import 'package:shared_preferences/shared_preferences.dart';

class GameStorage {
  static const _fenKey = "saved_fen";
  static const _historyKey = "saved_history";

  static Future<void> saveGame(String fen, List<String> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fenKey, fen);
    await prefs.setStringList(_historyKey, history);
  }

  static Future<String?> loadFEN() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fenKey);
  }

  static Future<List<String>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_fenKey);
    await prefs.remove(_historyKey);
  }

  static Future<void> clearGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("fen");
    await prefs.remove("history");
  }
}
