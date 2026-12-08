import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences(this._prefs);

  static const emailKey = 'saved_email';

  final SharedPreferences _prefs;

  Future<void> saveEmail(String email) {
    return _prefs.setString(emailKey, email);
  }

  String? readEmail() => _prefs.getString(emailKey);

  Future<void> clearEmail() {
    return _prefs.remove(emailKey);
  }

  Future<void> clearAll() {
    return _prefs.clear();
  }
}
