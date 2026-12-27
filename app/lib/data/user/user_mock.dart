import '../../models/app_user.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'user_repository.dart';

/// บัญชีผู้ใช้จำลอง
class UserMock implements UserRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<AppUser> profile() async {
    await _store.wait();
    return _store.toUser(_store.currentUser);
  }

  @override
  Future<AppUser> update({required String name, required String phone}) =>
      _changeMine({'name': name, 'phone': phone});

  @override
  Future<AppUser> uploadPhoto(String filePath) => _changeMine({'photo': filePath});

  @override
  Future<void> changePassword({required String oldPassword, required String newPassword}) async {
    await _store.wait();
    _myAccount(oldPassword)['password'] = newPassword;
  }

  @override
  Future<void> deleteAccount(String password) async {
    await _store.wait();
    _myAccount(password); // ตรวจรหัสผ่านก่อนลบ
    _remove(_store.currentUserId);
  }

  @override
  Future<Uri> telegramLink() async {
    // ของจริงต้องไปกดยืนยันใน Telegram ก่อน ตัวจำลองถือว่าเชื่อมสำเร็จเลย
    await _changeMine({'telegram': true, 'notify_telegram': true});
    return Uri.parse('https://telegram.org');
  }

  @override
  Future<void> setTelegramEnabled(bool enabled) => _changeMine({'notify_telegram': enabled});

  @override
  Future<void> disconnectTelegram() => _changeMine({'telegram': false, 'notify_telegram': false});

  @override
  Future<void> disconnectLine() => _changeMine({'line': false});

  // โหมดจำลองไม่มีเซิร์ฟเวอร์ส่งพุช จึงไม่ต้องเก็บอะไร
  @override
  Future<void> savePushToken(String token) async {}

  @override
  Future<void> deletePushToken(String token) async {}

  @override
  Future<List<AppUser>> listAll() async {
    await _store.wait();
    return _store.users.map(_store.toUser).toList();
  }

  @override
  Future<List<AppUser>> caregivers() async =>
      (await listAll()).where((user) => !user.isAdmin).toList();

  @override
  Future<AppUser> byId(int id) async {
    await _store.wait();
    return _store.toUser(_store.byId(_store.users, id));
  }

  @override
  Future<void> adminUpdate(AppUser user) async {
    await _store.wait();
    _store.byId(_store.users, user.id).addAll({
      'name': user.name,
      'email': user.email,
      'role': user.role.name,
    });
    dataChanges.notify();
  }

  @override
  Future<void> adminDelete(int id) async {
    await _store.wait();
    _remove(_store.byId(_store.users, id)['id']);
  }

  Future<AppUser> _changeMine(Map<String, dynamic> changes) async {
    await _store.wait();
    final row = _store.currentUser..addAll(changes);
    dataChanges.notify();
    return _store.toUser(row);
  }

  /// บัญชีของคนที่ล็อกอินอยู่ ถ้ารหัสผ่านไม่ตรงจะโยน 400
  MockRow _myAccount(String password) {
    final account = _store.accounts.firstWhere((row) => row['user_id'] == _store.currentUserId);
    if (account['password'] == password) return account;
    throw const AppException('รหัสผ่านไม่ถูกต้อง', statusCode: 400);
  }

  /// ลบผู้ใช้ และเอาชื่อออกจากผู้ป่วยที่ดูแลกับประกาศที่เคยอ่าน
  void _remove(int id) {
    _store.users.removeWhere((row) => row['id'] == id);
    _store.accounts.removeWhere((row) => row['user_id'] == id);
    for (final patient in _store.patients) {
      (patient['caregiver_ids'] as List).remove(id);
    }
    for (final announcement in _store.announcements) {
      (announcement['read_by'] as List).remove(id);
    }
    dataChanges.notify();
  }
}
