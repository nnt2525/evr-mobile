import 'package:flutter/material.dart';

import '../theme.dart';

/// กล่องขาวมุมมน ใช้วางเนื้อหาเกือบทุกหน้า ใส่ onTap แล้วกดได้ทั้งใบ
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;

  /// ใช้ AppColors.dangerBorder หรือ warningBorder กับการ์ดที่มีเรื่องต้องสนใจ
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias, // ให้เงาตอนกดไม่ล้นออกนอกมุมมน
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
