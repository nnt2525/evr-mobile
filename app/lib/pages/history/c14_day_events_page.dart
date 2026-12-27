import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C14 เหตุการณ์รายวัน · เจ้าของ: นนท์
/// ภาพ: design/mockup/C14_day_events.png · รายละเอียด: docs/people/nont.md
class DayEventsPage extends StatelessWidget {
  const DayEventsPage({super.key, required this.date});

  /// วันที่จะแสดง
  final DateTime date;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C14');
}
