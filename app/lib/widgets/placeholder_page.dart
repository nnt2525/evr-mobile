import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../pages/page_info.dart';
import '../state/auth_state.dart';
import '../theme.dart';
import 'buttons.dart';
import 'state_views.dart';

/// หน้าเปล่าที่ยังไม่ได้ทำ เจ้าของหน้าเขียนหน้าจริงแทนตัวนี้ (พิมพ์ /evr-page ตามด้วยรหัส)
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.code, {super.key, this.showLogout = false});

  /// รหัสหน้า ใช้หาชื่อและเจ้าของจาก pages/page_info.dart
  final String code;

  /// ปุ่มออกจากระบบชั่วคราวในหน้าบัญชี ใช้จนกว่าหน้าจริงจะเสร็จ
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    final info = pageInfo(code);
    return Scaffold(
      appBar: AppBar(title: Text(info.title)),
      body: Center(
        child: SingleChildScrollView(
          child: EmptyView(
            icon: Icons.construction_outlined,
            message: '$code ${info.title}\nเจ้าของ: ${info.owner.label}\nหน้านี้ยังไม่ได้ทำ',
            action: Column(
              spacing: AppSizes.gap,
              children: [
                if (kDebugMode)
                  OutlinedButton(
                    onPressed: () => context.push('/dev/pages'),
                    child: const Text('ดูหน้าทั้งหมด'),
                  ),
                if (showLogout)
                  DangerButton(
                    label: 'ออกจากระบบ',
                    icon: Icons.logout,
                    onPressed: context.read<AuthState>().logout,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
