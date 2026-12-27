import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C09 บันทึกการดูแล · เจ้าของ: อัง
/// ภาพ: design/mockup/C09_care_notes.png · รายละเอียด: docs/people/ang.md
class CareNotesPage extends StatelessWidget {
  const CareNotesPage({super.key, required this.patientId});

  /// บันทึกของผู้ป่วยคนไหน
  final int patientId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C09');
}
