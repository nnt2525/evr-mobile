import 'package:flutter/material.dart';

/// แถบตัวกรอง เลือกได้ทีละอัน จอแคบจะขึ้นบรรทัดใหม่ให้เอง
///
/// FilterChips(
///   options: {'all': 'ทั้งหมด (5)', 'offline': 'ออฟไลน์ (2)'},
///   selected: _filter,
///   onSelected: (value) => setState(() => _filter = value),
/// )
class FilterChips<T> extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// ค่าที่ใช้ในโค้ด จับคู่กับข้อความบนปุ่ม
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ChoiceChip(
            label: Text(label),
            selected: value == selected,
            onSelected: (_) => onSelected(value),
          ),
      ],
    );
  }
}
