import '../../models/alert_event.dart';

/// คำสั่งเกี่ยวกับเหตุฉุกเฉิน ผู้ดูแลเห็นเฉพาะเหตุของผู้ป่วยตัวเอง
abstract interface class AlertRepository {
  /// เหตุที่ยังไม่ปิด ใหม่สุดก่อน
  Future<List<AlertEvent>> active();

  /// เหตุทั้งหมดในช่วงวันที่ นับรวมวันแรกและวันสุดท้าย ไม่ใส่วันที่ = ทุกเหตุ ใหม่สุดก่อน
  Future<List<AlertEvent>> history({DateTime? from, DateTime? to});

  /// เหตุเดียวแบบครบทุกช่อง รวมโรคประจำตัวและเบอร์ญาติ
  Future<AlertEvent> detail(int id);

  /// บอกทุกคนว่าฉันกำลังไปช่วย ถ้ามีคนรับทราบไปก่อนแล้วจะโยน AppException 409 ที่มีชื่อคนนั้น
  Future<void> acknowledge(int id);

  /// ปิดเหตุ result เลือกจาก alertResults
  Future<void> resolve(
    int id, {
    required String result,
    required String finding,
    required String action,
  });

  /// ดึงข้อมูลสำเร็จครั้งล่าสุดเมื่อไร (null = ยังไม่เคย)
  Future<DateTime?> lastSyncedAt();
}
