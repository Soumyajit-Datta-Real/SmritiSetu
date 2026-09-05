// Cross-platform local database abstraction. Use `LocalDatabase.instance` to access.

export 'local_database_io.dart'
    if (dart.library.html) 'local_database_web.dart';
