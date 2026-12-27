import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C16 ตั้งรอบตรวจเยี่ยม · เจ้าของ: นนท์
/// ภาพ: design/mockup/C16_round_form.png · รายละเอียด: docs/people/nont.md
class RoundFormPage extends StatelessWidget {
  const RoundFormPage({super.key, this.roundId});

  /// null = ตั้งรอบใหม่ มีเลข = แก้ไขรอบนั้น
  final int? roundId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C16');
}
