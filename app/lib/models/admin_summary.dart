/// เรื่องที่ผู้ดูแลระบบต้องจัดการ
enum AttentionKind { boardOffline, noCaregiver, micFault }

/// หนึ่งบรรทัดในรายการที่ต้องดำเนินการของหน้า A01
class AttentionItem {
  const AttentionItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final AttentionKind kind;
  final String title;
  final String subtitle;

  /// หน้าที่แก้เรื่องนั้นได้
  final String route;
}

/// ตัวเลขทั้งระบบสำหรับหน้า A01
class AdminSummary {
  const AdminSummary({
    required this.caregivers,
    required this.admins,
    required this.patients,
    required this.unassignedPatients,
    required this.devices,
    required this.onlineDevices,
    required this.offlineDevices,
    required this.inactiveDevices,
    required this.alertsToday,
    required this.unresolvedAlerts,
    required this.attention,
  });

  final int caregivers;
  final int admins;
  final int patients;

  /// ผู้ป่วยที่ยังไม่มีผู้ดูแล
  final int unassignedPatients;
  final int devices;
  final int onlineDevices;
  final int offlineDevices;
  final int inactiveDevices;
  final int alertsToday;
  final int unresolvedAlerts;
  final List<AttentionItem> attention;

  int get users => caregivers + admins;
}
