import 'package:flutter/material.dart';

import '../theme.dart';
import 'app_card.dart';

/// ตัวเลือกหนึ่งแถว กดได้ทั้งแถว อันที่เลือกอยู่มีขอบน้ำเงิน
/// - เลือกได้อันเดียว (C08 A12): วงกลมอยู่ด้านซ้าย
/// - เลือกได้หลายอัน multiple (A04): ช่องติ๊กอยู่ด้านขวา
class SelectTile extends StatelessWidget {
  const SelectTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.trailing,
    this.multiple = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  /// ด้านหน้าหัวข้อ เช่น InitialAvatar
  final Widget? leading;

  /// ด้านท้าย เช่น StatusPill
  final Widget? trailing;
  final bool multiple;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mark = Icon(switch ((multiple, selected)) {
      (true, true) => Icons.check_box,
      (true, false) => Icons.check_box_outline_blank,
      (false, true) => Icons.radio_button_checked,
      (false, false) => Icons.radio_button_unchecked,
    }, color: selected ? AppColors.primary : AppColors.textSecondary);
    // MergeSemantics ให้โปรแกรมอ่านหน้าจออ่านชื่อพร้อมบอกว่าเลือกอยู่หรือไม่ในครั้งเดียว
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: !multiple,
        child: AppCard(
          onTap: onTap,
          color: selected ? AppColors.selected : AppColors.surface,
          borderColor: selected ? AppColors.primary : AppColors.border,
          child: Row(
            children: [
              if (!multiple) ...[mark, const SizedBox(width: 12)],
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    if (subtitle != null) Text(subtitle!, style: text.bodySmall),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              if (multiple) ...[const SizedBox(width: 8), mark],
            ],
          ),
        ),
      ),
    );
  }
}
