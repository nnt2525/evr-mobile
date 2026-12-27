import '../../models/app_user.dart';
import '../../services/token_storage.dart';
import '../app_exception.dart';
import '../mock_store.dart';
import 'auth_repository.dart';

/// ล็อกอินจำลอง บัญชีทดลองอยู่ในหัวข้อ mock_accounts ของ docs/mock_data.json
class AuthMock implements AuthRepository, MockData {
  final _store = MockStore.instance;
  final _tokens = TokenStorage();

  /// รหัส 6 หลักที่ใช้ได้เสมอในโหมดจำลอง เพราะไม่ได้ส่งอีเมลจริง
  static const resetCode = '123456';

  /// บัตรผ่านจำลองคือคำนี้ตามด้วยเลขผู้ใช้ เช่น mock:2
  static const _tokenPrefix = 'mock:';

  @override
  Future<AppUser> login(String email, String password) async {
    await _store.wait();
    final account = _store.accounts
        .where((row) => row['email'] == email.toLowerCase() && row['password'] == password)
        .firstOrNull;
    if (account == null) {
      throw const AppException('อีเมลหรือรหัสผ่านไม่ถูกต้อง', statusCode: 401);
    }
    final user = _store.byId(_store.users, account['user_id']);
    if (user['is_verified'] == false) {
      user['is_verified'] = true; // ไม่มีอีเมลจริงให้กด จึงถือว่ายืนยันแล้วในครั้งถัดไป
      throw const AppException('กรุณายืนยันอีเมลก่อนเข้าสู่ระบบ', statusCode: 403);
    }
    await _tokens.write('$_tokenPrefix${user['id']}');
    return _store.toUser(user);
  }

  @override
  Future<AppUser?> restoreSession() async {
    await _store.wait();
    final token = await _tokens.read();
    if (token == null || !token.startsWith(_tokenPrefix)) return null;
    final user = _store.find(_store.users, int.tryParse(token.substring(_tokenPrefix.length)));
    return user == null ? null : _store.toUser(user);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _store.wait();
    if (_store.users.any((row) => row['email'] == email.toLowerCase())) {
      throw const AppException('อีเมลนี้ถูกใช้งานแล้ว', statusCode: 400);
    }
    final id = _store.nextId(_store.users);
    _store.users.add({
      'id': id,
      'name': name,
      'email': email.toLowerCase(),
      'phone': phone,
      'role': 'caregiver',
      'is_verified': false,
    });
    _store.accounts.add({'email': email.toLowerCase(), 'password': password, 'user_id': id});
  }

  @override
  Future<void> resendVerification(String email) => _store.wait();

  @override
  Future<void> forgotPassword(String email) => _store.wait();

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _store.wait();
    final account = _store.accounts.where((row) => row['email'] == email.toLowerCase()).firstOrNull;
    if (account == null || code != resetCode) {
      throw const AppException('รหัสไม่ถูกต้องหรือหมดอายุแล้ว', statusCode: 400);
    }
    account['password'] = newPassword;
  }

  @override
  Future<void> logout() => _tokens.delete();
}
