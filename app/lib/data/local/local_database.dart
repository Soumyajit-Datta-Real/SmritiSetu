import 'local_store.dart';
import 'open_store.dart';

class LocalDatabase {
  static LocalStore? _store;

  static Future<LocalStore> get instance async {
    _store ??= await openPlatformStore();
    return _store!;
  }

  static Future<void> setMeta(String key, String value) async {
    final db = await instance;
    await db.insert('sync_metadata', {'key': key, 'value': value});
  }

  static Future<String?> getMeta(String key) async {
    final db = await instance;
    final row = await db.query('sync_metadata', where: 'key = ?', whereArgs: [key]);
    return row.isNotEmpty ? row.first['value'] as String : null;
  }

  static Future<int> pendingCount() async {
    final db = await instance;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM sync_queue');
    final value = result.first['c'];
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }
}
