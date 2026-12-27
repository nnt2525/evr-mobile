import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C04 ปิดเหตุ · เจ้าของ: นนท์
/// ภาพ: design/mockup/C04_alert_close.png · รายละเอียด: docs/people/nont.md
class AlertClosePage extends StatelessWidget {
  const AlertClosePage({super.key, required this.alertId});

  /// เลขเหตุที่จะปิด
  final int alertId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C04');
}
