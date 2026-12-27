import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// A10 สร้าง/แก้ไขประกาศ · เจ้าของ: กิต
/// ภาพ: design/mockup/A10_announcement_form.png · รายละเอียด: docs/people/kit.md
class AnnouncementFormPage extends StatelessWidget {
  const AnnouncementFormPage({super.key, this.announcementId});

  /// null = สร้างประกาศใหม่ มีเลข = แก้ไขประกาศนั้น
  final int? announcementId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('A10');
}
