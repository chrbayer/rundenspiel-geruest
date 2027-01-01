import 'package:shared_preferences/shared_preferences.dart';

/// Where texts are kept between two starts of the app. The keys belong to the
/// game.
abstract class TextStorage {
  Future<Set<String>> keys();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class PreferencesStorage implements TextStorage {
  final _prefs = SharedPreferencesAsync();

  @override
  Future<Set<String>> keys() => _prefs.getKeys();
  @override
  Future<String?> read(String key) => _prefs.getString(key);
  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
