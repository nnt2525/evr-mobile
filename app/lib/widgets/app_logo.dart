import 'package:flutter/material.dart';

import '../theme.dart';

/// โลโก้ของแอป: แท่งเสียงสามแท่งในกล่องมุมมน (ผู้ดูแลระบบใช้สีเข้ม AppColors.text)
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.color = AppColors.primary});

  final double size;
  final Color color;

  /// ความสูงของแต่ละแท่ง เทียบกับขนาดโลโก้
  static const _barHeights = [0.17, 0.33, 0.2];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * 0.26)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final height in _barHeights)
            Container(
              width: size * 0.045,
              height: size * height,
              margin: EdgeInsets.symmetric(horizontal: size * 0.022),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
        ],
      ),
    );
  }
}
