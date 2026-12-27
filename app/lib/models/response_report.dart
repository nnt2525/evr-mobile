/// เวลาตอบสนองของผู้ดูแลหนึ่งคน
class CaregiverResponse {
  const CaregiverResponse({
    required this.userId,
    required this.name,
    required this.count,
    required this.average,
  });

  final int userId;
  final String name;

  /// รับทราบไปกี่เหตุ
  final int count;
  final Duration average;
}

/// รายงานเวลารับทราบเหตุของหนึ่งเดือน ใช้ในหน้า A13
class ResponseReport {
  const ResponseReport({
    required this.total,
    required this.waiting,
    required this.average,
    required this.byCaregiver,
  });

  final int total;

  /// เหตุที่ยังไม่มีคนรับทราบ
  final int waiting;

  /// เฉลี่ยเฉพาะเหตุที่มีคนรับทราบแล้ว (null = ยังไม่มีเลย)
  final Duration? average;

  /// เรียงจากคนที่ตอบสนองเร็วที่สุด
  final List<CaregiverResponse> byCaregiver;
}
