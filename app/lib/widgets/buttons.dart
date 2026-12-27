import 'package:flutter/material.dart';

import '../theme.dart';

/// ปุ่มหลักของหน้า เต็มความกว้าง
/// ระหว่างรอเซิร์ฟเวอร์ (loading) จะหมุนและกดไม่ได้ กันกดซ้ำจนบันทึกสองรอบ
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.color = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  /// AppColors.success สำหรับปิดเหตุ, AppColors.emergency สำหรับลบถาวร
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: color),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : _IconAndLabel(icon: icon, label: label),
      ),
    );
  }
}

/// ปุ่มขอบแดง ใช้เปิดเรื่องที่ต้องยืนยันอีกที เช่น ลบผู้ป่วย
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.emergency,
          side: const BorderSide(color: AppColors.dangerBorder),
        ),
        onPressed: onPressed,
        child: _IconAndLabel(icon: icon, label: label),
      ),
    );
  }
}

class _IconAndLabel extends StatelessWidget {
  const _IconAndLabel({required this.icon, required this.label});

  final IconData? icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}
