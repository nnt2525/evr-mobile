import 'package:flutter/material.dart';

import '../theme.dart';

/// โครงของหน้าก่อนล็อกอิน (G01–G05): พื้นขาว มีปุ่ม Back ถ้ามีหน้าก่อนหน้า
/// เลื่อนได้เมื่อจอเล็กหรือคีย์บอร์ดขึ้น จึงไม่ล้น
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child, this.footer});

  final Widget child;

  /// ส่วนที่อยู่ล่างสุดของจอ เช่น ยังไม่มีบัญชี? สมัครสมาชิก
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final canGoBack = ModalRoute.of(context)?.canPop ?? false;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: canGoBack ? AppBar(shape: const Border()) : null, // ไม่มีเส้นใต้แถบบน
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              // สูงอย่างน้อยเท่าจอ footer จึงลงไปอยู่ล่างสุดได้
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [child, ?footer],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
