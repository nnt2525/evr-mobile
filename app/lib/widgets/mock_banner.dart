import 'package:flutter/material.dart';

import '../data/repos.dart';
import '../theme.dart';

/// ป้าย "ข้อมูลจำลอง" ที่มุมล่างซ้าย แสดงเมื่อหน้านั้นยังใช้ข้อมูลจำลองอยู่อย่างน้อยหนึ่งเรื่อง
/// กันคนที่ได้แอปไปทดสอบเข้าใจผิดว่าเป็นเหตุฉุกเฉินจริง ต่อ API ครบแล้วป้ายหายเอง
/// ไม่วางมุมบน เพราะรูปแบตเตอรี่และปุ่มบนแถบชื่อหน้าจะทับกันจนอ่านไม่ออก
class MockBanner extends StatelessWidget {
  const MockBanner({super.key, required this.topics, required this.child});

  /// ข้อมูลเรื่องที่หน้านี้ใช้ กำหนดไว้ใน pages/page_info.dart
  final List<Topic> topics;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!topics.any(Repos.isMock)) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          left: 0,
          bottom: MediaQuery.paddingOf(context).bottom, // อยู่เหนือปุ่มนำทางของ Android
          child: Banner(
            message: 'ข้อมูลจำลอง',
            location: BannerLocation.bottomStart,
            color: AppColors.orange,
            textStyle: Theme.of(
              context,
            ).textTheme.labelSmall!.copyWith(fontSize: 10, color: Colors.white),
            child: const SizedBox.square(dimension: 60),
          ),
        ),
      ],
    );
  }
}
