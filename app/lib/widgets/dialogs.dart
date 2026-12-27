import 'package:flutter/material.dart';

import '../theme.dart';

/// กล่องยืนยันก่อนทำเรื่องที่ย้อนไม่ได้ เช่น ลบ คืน true เมื่อกดยืนยัน
///
/// final ok = await confirmDialog(context, title: 'ลบผู้ป่วย?', message: '...', confirmLabel: 'ลบ');
/// if (!ok) return;
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.emergency) : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false; // แตะนอกกล่องหรือกด Back ถือว่ายกเลิก
}

/// ข้อความสั้น ๆ ด้านล่างจอ เช่น บันทึกแล้ว ใช้ isError: true เมื่อทำไม่สำเร็จ
void showMessage(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? AppColors.emergency : null),
    );
}
