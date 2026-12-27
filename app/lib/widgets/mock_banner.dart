import 'package:flutter/material.dart';

import '../data/repos.dart';
import '../theme.dart';

/// ป้าย "ข้อมูลจำลอง" ที่มุมจอ แสดงเมื่อหน้านั้นยังใช้ข้อมูลจำลองอยู่อย่างน้อยหนึ่งเรื่อง
/// กันคนที่ได้แอปไปทดสอบเข้าใจผิดว่าเป็นเหตุฉุกเฉินจริง ต่อ API ครบแล้วป้ายหายเอง
class MockBanner extends StatelessWidget {
  const MockBanner({super.key, required this.topics, required this.child});

  /// ข้อมูลเรื่องที่หน้านี้ใช้ กำหนดไว้ใน pages/page_info.dart
  final List<Topic> topics;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!topics.any(Repos.isMock)) return child;
    return Banner(
      message: 'ข้อมูลจำลอง',
      location: BannerLocation.topEnd,
      color: AppColors.orange,
      textStyle: Theme.of(
        context,
      ).textTheme.labelSmall!.copyWith(fontSize: 10, color: Colors.white),
      child: child,
    );
  }
}
