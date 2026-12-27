import 'package:flutter/material.dart';

import '../theme.dart';

/// ไอคอนในกล่องสีอ่อนมุมมน
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, this.tone = Tone.blue, this.size = 40});

  final IconData icon;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(icon, size: size * 0.5, color: tone.foreground),
    );
  }
}

/// แถวเมนู: ไอคอน หัวข้อ คำอธิบาย และลูกศร
///
/// เป็นการ์ดเดี่ยว:       AppCard(padding: EdgeInsets.zero, child: MenuTile(...))
/// หลายแถวในการ์ดเดียว: AppCard(padding: EdgeInsets.zero, child: Column(children: [
///                       MenuTile(...), const Divider(), MenuTile(...)]))
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tone = Tone.blue,
    this.titleColor,
    this.trailing = const Icon(Icons.chevron_right),
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Tone tone;
  final Color? titleColor;

  /// ด้านขวาสุด ปกติเป็นลูกศร เปลี่ยนเป็นป้ายหรือสวิตช์ได้ ใส่ null ถ้าไม่ต้องการ
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconBox(icon, tone: tone),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium?.copyWith(color: titleColor)),
                  if (subtitle != null) Text(subtitle!, style: text.bodySmall),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
