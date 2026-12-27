import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// A04 มอบหมายผู้ดูแล · เจ้าของ: อัง
/// ภาพ: design/mockup/A04_assign_caregivers.png · รายละเอียด: docs/people/ang.md
class AssignCaregiversPage extends StatelessWidget {
  const AssignCaregiversPage({super.key, required this.patientId});

  /// เลขผู้ป่วยที่จะมอบหมายผู้ดูแล
  final int patientId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('A04');
}
