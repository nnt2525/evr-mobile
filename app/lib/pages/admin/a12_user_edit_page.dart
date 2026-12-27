import 'package:flutter/material.dart';

import '../../widgets/placeholder_page.dart';

/// A12 แก้ไขสิทธิ์ผู้ใช้ · เจ้าของ: กิต
/// ภาพ: design/mockup/A12_user_edit.png · รายละเอียด: docs/people/kit.md
class UserEditPage extends StatelessWidget {
  const UserEditPage({super.key, required this.userId});

  /// เลขผู้ใช้ที่จะแก้ไข
  final int userId;

  @override
  Widget build(BuildContext context) => const PlaceholderPage('A12');
}
