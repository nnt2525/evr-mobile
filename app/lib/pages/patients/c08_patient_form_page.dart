import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C08 เพิ่ม/แก้ไขผู้ป่วย · เจ้าของ: อัง
/// ภาพ: design/mockup/C08_patient_form.png · รายละเอียด: docs/people/ang.md
class PatientFormPage extends StatelessWidget {
  const PatientFormPage({super.key, this.patientId});

  /// null = เพิ่มผู้ป่วยใหม่ มีเลข = แก้ไขคนนั้น
  final int? patientId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C08');
}
