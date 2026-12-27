import 'package:flutter/foundation.dart';

/// ตัวกลางที่บอกว่า "มีข้อมูลเปลี่ยน"
/// หน้าที่ใช้ AsyncView ฟังตัวนี้อยู่ จึงโหลดใหม่เองเมื่อหน้าอื่นเพิ่ม แก้ หรือลบข้อมูล
/// เช่น ลบผู้ป่วยในหน้า C07 แล้ว ตัวเลขในหน้า C01 กับ C06 เปลี่ยนตาม
class DataChanges extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// ทั้งแอปใช้ตัวเดียวกัน ปุ่มรีเฟรชก็เรียก dataChanges.notify ได้
final dataChanges = DataChanges();
