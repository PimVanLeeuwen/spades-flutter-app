import 'package:shared_preferences/shared_preferences.dart';

/// Text stored by key on this device. An interface, so tests need no browser.
abstract interface class KeyValueStore {
  Future<Set<String>> keys();
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Keeps the data in the browser's local storage.
class DeviceStore implements KeyValueStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<Set<String>> keys() => _preferences.getKeys();

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
