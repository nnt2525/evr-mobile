/// ข้อผิดพลาดที่มีข้อความภาษาไทยพร้อมแสดงให้ผู้ใช้อ่าน
/// ทุก repository โยนตัวนี้ หน้าจอจึงแสดง '$error' ได้เลย
class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.field});

  final String message;

  /// เลขตอบกลับของเซิร์ฟเวอร์ เช่น 401 บัตรผ่านหมดอายุ 403 ไม่มีสิทธิ์ (null = ต่อเซิร์ฟเวอร์ไม่ได้)
  final int? statusCode;

  /// ช่องในฟอร์มที่ผิด ถ้าเซิร์ฟเวอร์บอกมา เช่น boardId
  final String? field;

  @override
  String toString() => message;
}
