import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';

/// แท็บหนึ่งอันในแถบเมนูล่าง
class AppTab {
  const AppTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// โครงของหน้าที่มีแถบเมนูล่าง เนื้อหาตรงกลางเปลี่ยนตามแท็บ แถบเมนูอยู่ที่เดิม
/// แต่ละแท็บจำตำแหน่งที่เลื่อนค้างไว้ของตัวเอง
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<AppTab> tabs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          // แตะแท็บเดิมซ้ำ = กลับไปหน้าแรกของแท็บนั้น
          onDestinationSelected: (index) =>
              shell.goBranch(index, initialLocation: index == shell.currentIndex),
          destinations: [
            for (final tab in tabs) NavigationDestination(icon: Icon(tab.icon), label: tab.label),
          ],
        ),
      ),
    );
  }
}
