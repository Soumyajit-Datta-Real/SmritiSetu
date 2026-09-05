import 'dart:convert';

import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'local_store.dart';

class NativeLocalStore implements LocalStore {
  NativeLocalStore(this._db);
  final Database _db;

  StoreRef<String, Map<String, Object?>> _store(String name) =>
      stringMapStoreFactory.store(name);

  bool _matches(
    Map<String, Object?> row,
    String? where,
    List<Object?>? whereArgs,
  ) {
    if (where == null || where.isEmpty) return true;
    final args = List<Object?>.from(whereArgs ?? []);
    var argIndex = 0;
    final parts = where.split(RegExp(r'\s+AND\s+', caseSensitive: false));
    for (final raw in parts) {
      final p = raw.trim();
      if (p.contains('=?') || p.contains('= ?')) {
        final key = p.split('=')[0].trim();
        final expected = args[argIndex++]?.toString();
        if (row[key]?.toString() != expected) return false;
      } else if (p.contains('=')) {
        final sp = p.split('=');
        if (row[sp[0].trim()]?.toString() != sp[1].trim()) return false;
      }
    }
    return true;
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    Object? conflictAlgorithm,
  }) async {
    final store = _store(table);
    final key =
        (values['id'] ?? values['key'])?.toString() ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final copy = Map<String, Object?>.from(values);
    copy['id'] = key;
    await store.record(key).put(_db, copy.cast<String, Object?>());
    return 1;
  }

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    final store = _store(table);
    final records = await store.find(_db);
    var rows = records
        .map((r) => Map<String, Object?>.from(r.value))
        .where((r) => _matches(r, where, whereArgs))
        .toList();
    if (orderBy != null && orderBy.isNotEmpty) {
      final desc = orderBy.toUpperCase().contains('DESC');
      final col = orderBy.split(' ').first;
      rows.sort((a, b) {
        final av = a[col]?.toString() ?? '';
        final bv = b[col]?.toString() ?? '';
        return desc ? bv.compareTo(av) : av.compareTo(bv);
      });
    }
    return rows;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final store = _store(table);
    final records = await store.find(_db);
    final before = records.length;
    final toDelete = records
        .where(
          (r) => _matches(Map<String, Object?>.from(r.value), where, whereArgs),
        )
        .toList();
    for (final r in toDelete) {
      await store.record(r.key).delete(_db);
    }
    return before - toDelete.length;
  }

  @override
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    if (sql.toUpperCase().contains('COUNT(*)')) {
      final records = await _store('sync_queue').find(_db);
      return [
        {'c': records.length},
      ];
    }
    return [];
  }
}

Future<LocalStore> openLocalStore() async {
  final dir = await getApplicationDocumentsDirectory();
  final dbPath = p.join(dir.path, 'smriti_setu.db');
  final db = await databaseFactoryIo.openDatabase(dbPath);
  return NativeLocalStore(db);
}
