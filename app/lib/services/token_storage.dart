import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// เก็บบัตรผ่าน (token) ที่ได้ตอนล็อกอินแบบเข้ารหัสในเครื่อง
/// ห้ามเก็บใน shared_preferences เพราะเป็นไฟล์ข้อความธรรมดา เปิดอ่านได้
class TokenStorage {
  static const _key = 'auth_token';
  static const _storage = FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  Future<void> delete() => _storage.delete(key: _key);
}
