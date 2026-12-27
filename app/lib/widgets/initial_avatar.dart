import 'dart:io';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/format.dart';

/// วงกลมตัวอักษรแรกของชื่อ ถ้ามีรูปจะแสดงรูปแทน
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(
    this.name, {
    super.key,
    this.size = 40,
    this.color = AppColors.primary,
    this.textColor = Colors.white,
    this.photoUrl = '',
  });

  final String name;
  final double size;

  /// ใช้ AppColors.patientAvatar(id) หรือ AppColors.userAvatar(id) ให้คนเดิมสีเดิมทุกหน้า
  final Color color;
  final Color textColor;

  /// ลิงก์รูปจากเซิร์ฟเวอร์ หรือที่อยู่ไฟล์ในเครื่อง ว่างไว้ = แสดงตัวอักษร
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? photo = switch (photoUrl) {
      '' => null,
      final url when url.startsWith('http') => NetworkImage(url),
      final path => FileImage(File(path)),
    };
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color,
      foregroundImage: photo,
      onForegroundImageError: photo == null ? null : (_, _) {}, // โหลดรูปไม่ได้ เห็นตัวอักษรแทน
      child: Text(
        nameInitial(name),
        textScaler: TextScaler.noScaling, // วงกลมขนาดคงที่ ตัวอักษรจึงไม่ขยายตามเครื่อง
        style: TextStyle(color: textColor, fontSize: size * 0.4, fontWeight: FontWeight.w600),
      ),
    );
  }
}
