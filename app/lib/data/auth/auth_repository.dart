import '../../models/app_user.dart';

/// คำสั่งเกี่ยวกับการเข้าสู่ระบบ
abstract interface class AuthRepository {
  /// รหัสผิดจะโยน AppException 401 · ยังไม่ยืนยันอีเมลจะโยน 403
  Future<AppUser> login(String email, String password);

  /// ตอนเปิดแอป ดูว่ายังล็อกอินค้างอยู่ไหม (null = ต้องล็อกอินใหม่)
  Future<AppUser?> restoreSession();

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  /// ส่งลิงก์ยืนยันอีเมลอีกครั้ง
  Future<void> resendVerification(String email);

  /// ส่งรหัส 6 หลักไปทางอีเมล สำเร็จเสมอแม้ไม่มีอีเมลนี้ กันคนมาเดาว่าใครมีบัญชี
  Future<void> forgotPassword(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> logout();
}
