import 'package:flutter/material.dart';

import '../theme.dart';
import 'app_card.dart';

/// การ์ดตัวเลขสรุป มีสองแบบ
/// - แบบใหญ่ (C01 A01): ชื่ออยู่บน ตัวเลข แล้วคำอธิบาย
/// - แบบเล็ก compact (A05 C13 A13): ตัวเลขอยู่กลาง ชื่ออยู่ล่าง วางเรียงกัน 3–4 ใบ
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.note,
    this.valueColor = AppColors.text,
    this.noteColor = AppColors.textSecondary,
    this.compact = false,
    this.onTap,
  });

  final String label;
  final String value;

  /// ตัวเล็กต่อท้ายตัวเลข เช่น /8 หรือ นาที
  final String unit;

  /// บรรทัดล่างสุดของแบบใหญ่ เช่น ออฟไลน์ 2 ตัว
  final String? note;
  final Color valueColor;
  final Color noteColor;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = Text.rich(
      TextSpan(
        text: value,
        style: text.headlineSmall?.copyWith(color: valueColor),
        children: [
          if (unit.isNotEmpty) TextSpan(text: compact ? ' $unit' : unit, style: text.bodySmall),
        ],
      ),
    );
    final caption = Text(
      label,
      style: text.bodySmall,
      textAlign: compact ? TextAlign.center : TextAlign.start,
    );

    return AppCard(
      onTap: onTap,
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 10)
          : const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: compact
            ? [FittedBox(child: number), caption] // จอแคบให้ตัวเลขย่อลงแทนที่จะล้น
            : [
                caption,
                number,
                if (note != null) Text(note!, style: text.bodySmall?.copyWith(color: noteColor)),
              ],
      ),
    );
  }
}
