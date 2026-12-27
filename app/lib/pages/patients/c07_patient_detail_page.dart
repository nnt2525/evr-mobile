import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C07 ข้อมูลผู้ป่วย · เจ้าของ: อัง
/// ภาพ: design/mockup/C07_patient_detail.png · รายละเอียด: docs/people/ang.md
class PatientDetailPage extends StatelessWidget {
  const PatientDetailPage({super.key, required this.patientId});

  /// เลขผู้ป่วยที่จะแสดง
  final int patientId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C07');
}
