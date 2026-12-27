import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// C10 เพิ่ม/แก้ไขบันทึก · เจ้าของ: อัง
/// ภาพ: design/mockup/C10_care_note_form.png · รายละเอียด: docs/people/ang.md
class CareNoteFormPage extends StatelessWidget {
  const CareNoteFormPage({super.key, required this.patientId, this.noteId});

  /// บันทึกของผู้ป่วยคนไหน
  final int patientId;

  /// null = เพิ่มบันทึกใหม่ มีเลข = แก้ไขบันทึกนั้น
  final int? noteId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('C10');
}
