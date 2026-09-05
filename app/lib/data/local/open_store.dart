import 'local_store.dart';
import 'local_store_native.dart' if (dart.library.html) 'local_store_web.dart' as impl;

Future<LocalStore> openPlatformStore() => impl.openLocalStore();
