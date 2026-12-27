// ตัวตรวจช่องกรอกที่หลายหน้าใช้ร่วมกัน ใส่ใน validator ของ TextFormField
// คืนข้อความเตือนถ้ากรอกผิด คืน null ถ้ากรอกถูก

/// รหัสผ่านใหม่ต้องยาวอย่างน้อยเท่านี้
const minPasswordLength = 8;

/// ช่องที่ห้ามเว้นว่าง: validator: (value) => validateRequired(value, 'ชื่อ')
String? validateRequired(String? value, String label) =>
    (value ?? '').trim().isEmpty ? 'กรุณากรอก$label' : null;

String? validateEmail(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'กรุณากรอกอีเมล';
  // มีตัวอักษร แล้ว @ แล้วชื่อเว็บที่มีจุด เช่น you@example.com
  final looksLikeEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
  return looksLikeEmail ? null : 'รูปแบบอีเมลไม่ถูกต้อง เช่น you@example.com';
}

/// ใช้ตอนตั้งรหัสผ่านใหม่ (G02 G05 X01) ตอนล็อกอินไม่ต้องตรวจความยาว
String? validateNewPassword(String? value) {
  if ((value ?? '').isEmpty) return 'กรุณากรอกรหัสผ่าน';
  return value!.length < minPasswordLength
      ? 'รหัสผ่านต้องยาวอย่างน้อย $minPasswordLength ตัวอักษร'
      : null;
}

/// เบอร์โทรไทย 9–10 หลัก ใส่ขีดหรือเว้นวรรคได้ เว้นว่างได้เพราะบางช่องไม่บังคับ
String? validatePhone(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
  if (digits.isEmpty) return null;
  return RegExp(r'^0\d{8,9}$').hasMatch(digits) ? null : 'เบอร์โทรไม่ถูกต้อง เช่น 081-234-5678';
}
