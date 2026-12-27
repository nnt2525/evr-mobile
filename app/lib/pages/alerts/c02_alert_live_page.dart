import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C02 แจ้งเตือนฉุกเฉิน · เจ้าของ: นนท์
/// ภาพ: design/mockup/C02_alert_live.png · รายละเอียด: docs/people/nont.md
class AlertLivePage extends StatelessWidget {
  const AlertLivePage({super.key, required this.alertId});

  /// เลขเหตุที่จะแสดง
  final int alertId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C02');
}
