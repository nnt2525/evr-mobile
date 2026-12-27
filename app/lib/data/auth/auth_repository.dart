import '../../models/app_user.dart';

/// คำสั่งเกี่ยวกับการเข้าสู่ระบบ
abstract interface class AuthRepository {
  /// รหัสผิดจะโยน AppException 401 · ยังไม่ยืนยันอีเมลจะโยน 403
  ///
  /// คำตอบของ POST /api/auth/login ไม่มี id ของผู้ใช้ ตัวจริงจึงต้องเก็บบัตรผ่าน (token) ก่อน
  /// แล้วเรียก GET /api/user/profile เพื่อคืนผู้ใช้ที่มี id ครบ
  Future<AppUser> login(String email, String password);

  /// ตอนเปิดแอป ดูว่ายังล็อกอินค้างอยู่ไหม (null = ไม่มีบัตรผ่านในเครื่อง ต้องล็อกอินใหม่)
  /// ไม่มีเน็ตหรือบัตรผ่านหมดอายุ ให้โยน AppException ตามปกติ AuthState จัดการต่อให้เอง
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
