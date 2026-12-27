import 'package:flutter/material.dart';

import '../theme.dart';

/// หนึ่งบรรทัดของข้อมูล ชื่ออยู่ซ้าย ค่าอยู่ขวา ใส่ onTap แล้วค่ากลายเป็นลิงก์
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.monospace = false,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? valueColor;

  /// ตัวอักษรกว้างเท่ากันทุกตัว ใช้กับ MAC ของบอร์ด อ่านเทียบกันง่ายกว่า
  final bool monospace;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.titleSmall?.copyWith(
                color: valueColor ?? (onTap == null ? null : AppColors.primary),
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right, size: 20, color: AppColors.primary),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
        child: Center(child: row),
      ),
    );
  }
}
