import '../../models/visit_round.dart';

/// คำสั่งเกี่ยวกับรอบตรวจเยี่ยม เก็บในเครื่องนี้เท่านั้น ไม่ขึ้นเซิร์ฟเวอร์
abstract interface class RoundRepository {
  Future<List<VisitRound>> list();

  Future<VisitRound> byId(int id);

  /// id เป็น 0 = เพิ่มรอบใหม่ ไม่ใช่ 0 = แก้รอบเดิม
  Future<void> save(VisitRound round);

  /// เปิดหรือปิดการเตือนของรอบนี้
  Future<void> setEnabled(int id, bool enabled);

  Future<void> delete(int id);
}
