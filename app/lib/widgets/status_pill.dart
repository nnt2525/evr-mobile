import 'package:flutter/material.dart';

import '../theme.dart';

/// ป้ายสถานะเล็ก ๆ เช่น ยังไม่รับทราบ, ออนไลน์, A-301
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, required this.tone, this.showDot = false});

  final String label;
  final Tone tone;

  /// จุดกลมหน้าข้อความ ใช้กับสถานะออนไลน์และออฟไลน์
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: tone.background, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min, // กว้างเท่าข้อความ ไม่ยืดเต็มแถว
        children: [
          if (showDot) ...[
            Icon(Icons.circle, size: 8, color: tone.foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tone.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
