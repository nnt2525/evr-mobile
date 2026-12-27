import 'package:flutter/material.dart';

import '../theme.dart';

/// แท่งเทียบปริมาณ ชื่อกับตัวเลขอยู่บน แท่งอยู่ล่าง ใช้ในหน้าสถิติ (C13 A13)
class LabeledBar extends StatelessWidget {
  const LabeledBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.fraction,
    this.color = AppColors.primary,
  });

  final String label;
  final String valueText;

  /// ความยาวแท่ง 0 ถึง 1
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: text.bodyMedium)),
              const SizedBox(width: 8),
              Text(valueText, style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: fraction.clamp(0, 1).toDouble(), // เกินเป้าก็ไม่ให้แท่งล้น
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
