import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C03 รายละเอียดเหตุ · เจ้าของ: นนท์
/// ภาพ: design/mockup/C03_alert_detail.png · รายละเอียด: docs/people/nont.md
class AlertDetailPage extends StatelessWidget {
  const AlertDetailPage({super.key, required this.alertId});

  /// เลขเหตุที่จะแสดง
  final int alertId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C03');
}
