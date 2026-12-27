import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// A03 แก้ไขข้อมูลผู้ป่วย (ผู้ดูแลระบบ) · เจ้าของ: อัง
/// ภาพ: design/mockup/A03_admin_patient_edit.png · รายละเอียด: docs/people/ang.md
class AdminPatientEditPage extends StatelessWidget {
  const AdminPatientEditPage({super.key, required this.patientId});

  /// เลขผู้ป่วยที่จะแก้ไข
  final int patientId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('A03');
}
