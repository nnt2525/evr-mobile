import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/app_logo.dart';

/// หน้าโลโก้ แสดงชั่วครู่ตอนเปิดแอป ระหว่างตรวจว่ายังล็อกอินค้างอยู่ไหม
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.surface,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [AppLogo(size: 84), CircularProgressIndicator()],
      ),
    ),
  );
}
