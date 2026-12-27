import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// G05 ตั้งรหัสผ่านใหม่ · เจ้าของ: กิต
/// ภาพ: design/mockup/G05_reset_password.png · รายละเอียด: docs/people/kit.md
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, this.email});

  /// อีเมลที่ขอรหัสไว้ ส่งมาทาง extra ของ context.push
  final String? email;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('G05');
}
