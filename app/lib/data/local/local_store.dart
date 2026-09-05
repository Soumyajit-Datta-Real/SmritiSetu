class LocalStore {
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    Object? conflictAlgorithm,
  }) async =>
      0;

  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async =>
      [];

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async =>
      0;

  Future<List<Map<String, Object?>>> rawQuery(String sql, [List<Object?>? arguments]) async => [];
}
