import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// G03 ยืนยันอีเมล · เจ้าของ: อัง
/// ภาพ: design/mockup/G03_verify_email.png · รายละเอียด: docs/people/ang.md
class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, this.email});

  /// อีเมลที่เพิ่งสมัคร ส่งมาทาง extra ของ context.push
  final String? email;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('G03');
}
