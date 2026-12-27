import 'package:flutter/material.dart';

import '../theme.dart';

/// กล่องข้อความมีสี ใช้บอกข้อมูล เตือน หรือแจ้งว่าสำเร็จ (Tone.blue red yellow green)
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.message, required this.tone, this.title, this.icon});

  final String message;
  final Tone tone;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.lerp(tone.background, Colors.white, 0.5), // อ่อนกว่าป้ายสถานะครึ่งหนึ่ง
        border: Border.all(color: tone.background),
        borderRadius: BorderRadius.circular(AppSizes.controlRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: tone.foreground),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!, style: text.titleSmall?.copyWith(color: tone.foreground)),
                Text(message, style: text.bodySmall?.copyWith(color: tone.foreground)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
