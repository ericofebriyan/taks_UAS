import 'local_store_stub.dart'
    if (dart.library.html) 'local_store_web.dart';

class WebLocalStore {
  static String? read(String key) => readWebLocalValue(key);
  static void write(String key, String value) => writeWebLocalValue(key, value);
}
