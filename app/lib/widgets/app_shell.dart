import 'package:flutter/foundation.dart';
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
    final isFirstTab = shell.currentIndex == 0;
    // กด Back ที่แท็บอื่นจะกลับแท็บแรกก่อน กดที่แท็บแรกจึงออกจากแอป เหมือนแอป Android ทั่วไป
    return PopScope(
      canPop: isFirstTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: NotificationListener<NavigationNotification>(
        // แท็บที่เพิ่งเปิดครั้งแรกจะบอก Android ว่า "ไม่มีหน้าให้ย้อนแล้ว" กด Back แล้วแอปจะปิดทันที
        // จึงต้องดักไว้แล้วบอกใหม่ว่าแอปจัดการ Back เอง
        onNotification: (notification) {
          if (isFirstTab || notification.canHandlePop) return false;
          const NavigationNotification(canHandlePop: true).dispatch(context);
          return true;
        },
        child: Scaffold(
          body: shell,
          bottomNavigationBar: GestureDetector(
            // ตอนรันแบบ debug กดค้างที่แถบนี้จะเปิดหน้ารวมลิงก์ทุกหน้า
            onLongPress: kDebugMode ? () => context.push('/dev/pages') : null,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                // แตะแท็บเดิมซ้ำ = กลับไปหน้าแรกของแท็บนั้น
                onDestinationSelected: (index) =>
                    shell.goBranch(index, initialLocation: index == shell.currentIndex),
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(icon: Icon(tab.icon), label: tab.label, tooltip: ''),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
