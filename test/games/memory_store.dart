import 'package:spades/games/key_value_store.dart';

/// A store that lives in memory. Set [failWrites] to act like full storage.
class MemoryStore implements KeyValueStore {
  final Map<String, String> data;
  bool failWrites = false;

  MemoryStore([Map<String, String>? data]) : data = data ?? {};

  @override
  Future<Set<String>> keys() async => data.keys.toSet();

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('Storage is full');
    data[key] = value;
  }

  @override
  Future<void> remove(String key) async => data.remove(key);
}
