Local database abstraction

This folder provides `LocalDatabase` with a consistent API for native and web.

Usage:

```dart
import 'package:smriti_setu/core/local_db/local_database.dart';

await LocalDatabase.instance.init();
await LocalDatabase.instance.put('patients', 'patient-1', {'name':'Alice'});
final p = await LocalDatabase.instance.get('patients', 'patient-1');
```

Notes:
- On native platforms the DB is stored in app documents (Sembast IO).
- On web the DB uses IndexedDB via `sembast_web`.
