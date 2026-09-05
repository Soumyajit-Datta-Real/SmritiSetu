import 'dart:async';
import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._internal();
  LocalDatabase._internal();

  late Database _db;
  final _stores = <String, StoreRef>{};

  Future<void> init({String dbName = 'smriti_setu.db'}) async {
    _db = await databaseFactoryWeb.openDatabase(dbName);
  }

  StoreRef _store(String name) {
    return _stores.putIfAbsent(name, () => stringMapStoreFactory.store(name));
  }

  Future<void> put(String storeName, String key, Map<String, dynamic> value) async {
    final store = _store(storeName);
    await store.record(key).put(_db, value);
  }

  Future<Map<String, dynamic>?> get(String storeName, String key) async {
    final store = _store(storeName);
    final rec = await store.record(key).get(_db) as Map<String, dynamic>?;
    return rec;
  }

  Future<List<Map<String, dynamic>>> getAll(String storeName) async {
    final store = _store(storeName);
    final records = await store.find(_db);
    return records.map((r) => Map<String, dynamic>.from(r.value)).toList();
  }

  Future<void> delete(String storeName, String key) async {
    final store = _store(storeName);
    await store.record(key).delete(_db);
  }
}
