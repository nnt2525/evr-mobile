/// ประเภทของแจ้งเตือน ชื่อตรงกับช่อง type ในตาราง notification_inbox
enum InboxType { emergency, device, round, announcement, resolved }

/// แจ้งเตือนมาจากไหน ชื่อตรงกับช่อง source ในตาราง notification_inbox
enum InboxSource {
  push('Online (FCM)'),
  local('Offline (Local)');

  const InboxSource(this.label);
  final String label;
}

/// แจ้งเตือนหนึ่งรายการในหน้า C05
class InboxItem {
  const InboxItem({
    required this.id,
    required this.type,
    required this.source,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.route,
    this.isRead = false,
  });

  final int id;
  final InboxType type;
  final InboxSource source;
  final String title;
  final String body;
  final DateTime receivedAt;

  /// แตะแล้วเปิดหน้าไหน (null = ไม่มีหน้าให้เปิด)
  /// ประกาศไม่มีหน้าของตัวเอง จึงเป็น /notifications?announcement=2 เลขท้ายคือ id ของประกาศ
  final String? route;
  final bool isRead;
}
