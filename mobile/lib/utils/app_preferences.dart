import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _keyRole = 'role';
  static const String _keyUser = 'user';

  static AppPreferences? _instance;
  final SharedPreferences? _prefs;

  AppPreferences._(this._prefs);

  static Future<AppPreferences> getInstance() async {
    if (_instance != null) return _instance!;
    final prefs = await SharedPreferences.getInstance();
    _instance = AppPreferences._(prefs);
    return _instance!;
  }

  Future<bool> setRole(String role) => _prefs!.setString(_keyRole, role);

  String? getRole() => _prefs!.getString(_keyRole);

  Future<bool> setUserJson(String userJson) =>
      _prefs!.setString(_keyUser, userJson);

  String? getUserJson() => _prefs!.getString(_keyUser);

  Future<void> clearSession() async {
    await _prefs!.remove(_keyRole);
    await _prefs.remove(_keyUser);
  }
}
