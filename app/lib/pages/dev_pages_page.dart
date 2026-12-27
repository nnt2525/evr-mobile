import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../state/auth_state.dart';
import '../state/page_access.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/info_box.dart';
import '../widgets/section_title.dart';
import 'page_info.dart';

/// รวมลิงก์ทุกหน้าแยกตามเจ้าของ ใช้ตอนอาจารย์ตรวจ มีเฉพาะตอนรันแบบ debug
/// เปิดได้สองทาง: ปุ่มในหน้าเปล่า หรือกดค้างที่แถบเมนูล่าง
class DevPagesPage extends StatelessWidget {
  const DevPagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.isLoggedIn ? auth.user : null;
    return Scaffold(
      appBar: AppBar(title: const Text('หน้าทั้งหมด')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.page),
          children: [
            InfoBox(
              tone: Tone.blue,
              title: user == null ? 'ยังไม่ได้ล็อกอิน' : 'ล็อกอินอยู่: ${user.name}',
              message: 'แถวสีจางคือหน้าที่สิทธิ์นี้เปิดไม่ได้ ต้องเปลี่ยนบัญชีก่อน',
            ),
            for (final owner in PageOwner.values) ..._ownerSection(context, owner, user),
          ],
        ),
      ),
    );
  }

  List<Widget> _ownerSection(BuildContext context, PageOwner owner, AppUser? user) {
    final pages = allPages.where((page) => page.owner == owner);
    final counted = pages.where((page) => page.counted).length;
    return [
      const SizedBox(height: 20),
      SectionTitle('${owner.label} · หน้าหลัก $counted หน้าเสริม ${pages.length - counted}'),
      const SizedBox(height: 8),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final page in pages)
              for (final route in page.paths)
                ListTile(
                  enabled: canOpen(user, Uri.parse(route).path),
                  leading: Text(page.code),
                  title: Text(page.title),
                  subtitle: Text(route),
                  onTap: () => isTab(route) ? context.go(route) : context.push(route),
                ),
          ],
        ),
      ),
    ];
  }
}
