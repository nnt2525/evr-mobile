import '../../models/care_note.dart';

/// คำสั่งเกี่ยวกับบันทึกการดูแล แก้และลบได้เฉพาะบันทึกของตัวเอง ของคนอื่นจะโยน AppException 403
abstract interface class CareNoteRepository {
  /// บันทึกของผู้ป่วยคนหนึ่ง ใหม่สุดก่อน
  Future<List<CareNote>> list(int patientId);

  Future<CareNote> byId(int patientId, int id);

  /// คืนบันทึกที่เพิ่ม ถ้า isPending เป็น true แปลว่าเก็บในเครื่องไว้ก่อน รอส่ง
  Future<CareNote> create({
    required int patientId,
    required CareNoteCategory category,
    required DateTime notedAt,
    required String detail,
  });

  Future<CareNote> update(
    int id, {
    required CareNoteCategory category,
    required DateTime notedAt,
    required String detail,
  });

  Future<void> delete(int id);
}
