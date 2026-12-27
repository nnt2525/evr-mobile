import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C05 กล่องการแจ้งเตือน · เจ้าของ: นนท์
/// ภาพ: design/mockup/C05_notifications.png · รายละเอียด: docs/people/nont.md
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, this.announcementId});

  /// ประกาศที่ให้เปิดอ่านทันที เช่น /notifications?announcement=2 (null = ไม่มี)
  final int? announcementId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C05');
}
