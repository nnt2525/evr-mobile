/// งานที่ทำตอนไม่มีเน็ต รอส่งขึ้นเซิร์ฟเวอร์
class PendingAction {
  const PendingAction({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.createdAt,
  });

  final int id;

  /// ชนิดของงาน เช่น care_note.create (ดูทั้งหมดใน docs/database.md)
  final String type;
  final String title;
  final String subtitle;
  final DateTime createdAt;
}

/// สรุปข้อมูลที่เก็บไว้ในเครื่อง ใช้ในหน้า C19
class LocalDataSummary {
  const LocalDataSummary({
    required this.lastSyncedAt,
    required this.patientCount,
    required this.alertCount,
    required this.databaseBytes,
    required this.pendingCount,
  });

  /// ดึงข้อมูลจากเซิร์ฟเวอร์สำเร็จครั้งล่าสุดเมื่อไร (null = ยังไม่เคย)
  final DateTime? lastSyncedAt;
  final int patientCount;

  /// เหตุย้อนหลัง 30 วันที่เก็บไว้
  final int alertCount;
  final int databaseBytes;
  final int pendingCount;
}
