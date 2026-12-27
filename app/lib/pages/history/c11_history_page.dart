import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';
import 'c12_history_calendar_tab.dart';
import 'c13_history_stats_tab.dart';

/// แท็บในหน้าประวัติ ชื่อตรงกับ ?tab= ใน route
enum HistoryTab { list, calendar, stats }

/// C11 ประวัติเหตุการณ์ · เจ้าของ: นนท์
/// ภาพ: design/mockup/C11_history.png · รายละเอียด: docs/people/nont.md
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, this.initialTab = HistoryTab.list});

  /// แท็บที่เปิดเป็นอันแรก เช่น /history?tab=stats เปิดแท็บสถิติ
  final HistoryTab initialTab;

  @override
  Widget build(BuildContext context) => switch (initialTab) {
    HistoryTab.list => const PlaceholderPage('C11'),
    HistoryTab.calendar => const HistoryCalendarTab(),
    HistoryTab.stats => const HistoryStatsTab(),
  };
}
