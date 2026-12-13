import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Lớp lưu trữ tối giản: có thể chạy trên Hive (IndexedDB) hoặc bộ nhớ tạm.
/// Nhờ lớp trừu tượng này, sau khi nối Firebase chỉ cần thay implementation.
abstract class Storage {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class MemoryStorage implements Storage {
  final Map<String, String> _data = {};

  @override
  String? read(String key) => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }
}

class HiveStorage implements Storage {
  HiveStorage(this._box);

  final Box<String> _box;

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);
}

/// Ưu tiên lưu bằng Hive; nếu môi trường không hỗ trợ thì dùng bộ nhớ tạm
/// để ứng dụng vẫn chạy được (dữ liệu sẽ mất khi tải lại trang).
Future<Storage> openStorage() async {
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>('fpt_tuyhoa_db');
    return HiveStorage(box);
  } catch (error) {
    debugPrint('Không mở được Hive, chuyển sang bộ nhớ tạm: $error');
    return MemoryStorage();
  }
}
