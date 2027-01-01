import 'dart:convert';

import 'backup.dart';
import 'storage.dart';

/// Things that are noted once and never change, like finished games. They stay
/// when the games themselves are deleted.
class Records {
  const Records(this._storage, this.prefix, {required this.isValid});

  final TextStorage _storage;

  /// Of the keys in the storage, so it must never change.
  final String prefix;

  /// Whether the game can read an entry. Others are left out.
  final bool Function(Map<String, dynamic> entry) isValid;

  bool _isReadable(Map<String, dynamic> entry) {
    try {
      return isValid(entry);
    } on Object {
      return false;
    }
  }

  /// By id, in no certain order.
  Future<Map<String, Map<String, dynamic>>> all() async {
    final entries = <String, Map<String, dynamic>>{};
    for (final key in await _storage.keys()) {
      if (!key.startsWith(prefix)) continue;
      try {
        final entry = jsonDecode((await _storage.read(key))!);
        if (entry is Map<String, dynamic> && _isReadable(entry)) {
          entries[key.substring(prefix.length)] = entry;
        }
      } on FormatException {
        continue;
      }
    }
    return entries;
  }

  /// Returns false if there is such an entry already, which then stays.
  Future<bool> add(String id, Map<String, dynamic> entry) async {
    if ((await all()).containsKey(id)) return false;
    await _storage.write('$prefix$id', jsonEncode(entry));
    return true;
  }

  /// The [key] is the name in the file. Adds what is not here yet.
  BackupPart backupPart(String key) => BackupPart(
    key,
    export: all,
    import: (data) async {
      if (data is! Map<String, dynamic>) return 0;
      final known = (await all()).keys.toSet();
      for (final MapEntry(key: id, :value) in data.entries) {
        if (known.contains(id) ||
            value is! Map<String, dynamic> ||
            !_isReadable(value)) {
          continue;
        }
        await _storage.write('$prefix$id', jsonEncode(value));
      }
      // Only whole games are counted.
      return 0;
    },
  );
}
