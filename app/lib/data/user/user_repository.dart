import '../../models/app_user.dart';

/// คำสั่งเกี่ยวกับบัญชีผู้ใช้
abstract interface class UserRepository {
  // บัญชีของฉันเอง

  Future<AppUser> profile();

  /// คืนข้อมูลหลังแก้แล้ว เอาไปใส่ใน AuthState.updateUser ให้ชื่อในหน้าอื่นเปลี่ยนตาม
  Future<AppUser> update({required String name, required String phone});

  /// ส่งรูปจากที่อยู่ไฟล์ในเครื่อง ต้องเล็กกว่า 4 MB
  Future<AppUser> uploadPhoto(String filePath);

  /// รหัสเดิมผิดจะโยน AppException 400
  Future<void> changePassword({required String oldPassword, required String newPassword});

  /// ลบบัญชีถาวร ต้องใส่รหัสผ่านยืนยัน
  Future<void> deleteAccount(String password);

  // ช่องทางรับแจ้งเตือน (หน้า C17)

  /// ลิงก์สำหรับเปิดแอป Telegram เพื่อเชื่อมบัญชี
  Future<Uri> telegramLink();

  Future<void> setTelegramEnabled(bool enabled);

  Future<void> disconnectTelegram();

  Future<void> disconnectLine();

  /// บอกเซิร์ฟเวอร์ว่าส่งพุชมาที่เครื่องนี้ได้ และบอกให้เลิกส่งตอนออกจากระบบ
  Future<void> savePushToken(String token);

  Future<void> deletePushToken(String token);

  // ด้านล่างใช้ได้เฉพาะผู้ดูแลระบบ

  /// ผู้ใช้ทุกคน
  Future<List<AppUser>> listAll();

  /// เฉพาะคนที่มีสิทธิ์ผู้ดูแลผู้ป่วย
  Future<List<AppUser>> caregivers();

  Future<AppUser> byId(int id);

  /// บันทึกทับทุกช่อง ให้แก้จาก AppUser เดิมด้วย copyWith จะได้ไม่มีช่องไหนหาย
  Future<void> adminUpdate(AppUser user);

  Future<void> adminDelete(int id);
}
