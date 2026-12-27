import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_exception.dart';
import '../../state/auth_state.dart';
import '../../theme.dart';
import '../../utils/validators.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/info_box.dart';

/// G01 เข้าสู่ระบบ · เจ้าของ: นนท์
/// ภาพ: design/mockup/G01_login.png · รายละเอียด: docs/people/nont.md
///
/// หน้าตัวอย่างของกลุ่ม หน้าอื่นที่มีฟอร์มให้เรียงส่วนต่าง ๆ แบบเดียวกัน:
/// ตัวแปรของหน้า → dispose → ฟังก์ชันตอนกดปุ่ม → build
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>(); // ใช้สั่งตรวจทุกช่องในฟอร์มพร้อมกัน
  final _email = TextEditingController(); // เก็บข้อความที่พิมพ์ในช่อง
  final _password = TextEditingController();
  bool _loading = false; // กำลังรอเซิร์ฟเวอร์ตอบ
  String? _error; // เหตุผลที่ล็อกอินไม่ผ่าน

  @override
  void dispose() {
    // ปิดหน้าแล้วคืนหน่วยความจำของช่องกรอกทุกช่อง
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return; // กรอกไม่ครบ ช่องนั้นขึ้นข้อความแดงเอง
    FocusScope.of(context).unfocus(); // เก็บคีย์บอร์ด จะได้เห็นข้อความใต้ฟอร์ม
    setState(() {
      _loading = true;
      _error = null;
    });

    final email = _email.text.trim();
    try {
      await context.read<AuthState>().login(email, _password.text);
      // สำเร็จแล้วไม่ต้องสั่งเปลี่ยนหน้า router.dart พาไปหน้าแรกตามสิทธิ์เอง
    } on AppException catch (error) {
      if (!mounted) return; // ผู้ใช้ออกจากหน้านี้ไปแล้วระหว่างรอ
      if (error.statusCode == 403) {
        context.push('/verify-email', extra: email); // ยังไม่ได้ยืนยันอีเมล
      } else {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sessionExpired = context.watch<AuthState>().sessionExpired;

    return AuthLayout(
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('ยังไม่มีบัญชี?', style: text.bodyMedium),
          TextButton(onPressed: () => context.push('/register'), child: const Text('สมัครสมาชิก')),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 40),
            const AppLogo(size: 84),
            const SizedBox(height: 12),
            Text(
              'Emergency Voice Rescuer',
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text('เข้าสู่ระบบ', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'ระบบแจ้งเตือนเสียงขอความช่วยเหลือสำหรับผู้ดูแลผู้ป่วย',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),
            LabeledField(
              label: 'อีเมล',
              child: TextFormField(
                controller: _email,
                validator: validateEmail,
                keyboardType: TextInputType.emailAddress, // คีย์บอร์ดที่มีปุ่ม @
                textInputAction: TextInputAction.next, // ปุ่มบนคีย์บอร์ดพาไปช่องถัดไป
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(hintText: 'you@example.com'),
              ),
            ),
            const SizedBox(height: 18),
            LabeledField(
              label: 'รหัสผ่าน',
              child: PasswordField(
                controller: _password,
                validator: (value) => validateRequired(value, 'รหัสผ่าน'),
                hint: '••••••••',
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero), // ชิดขอบขวาของช่องกรอก
                onPressed: () => context.push('/forgot'),
                child: const Text('ลืมรหัสผ่าน?'),
              ),
            ),
            if (_error != null)
              InfoBox(message: _error!, tone: Tone.red, icon: Icons.error_outline)
            else if (sessionExpired)
              const InfoBox(
                message: 'หมดเวลาใช้งานแล้ว กรุณาเข้าสู่ระบบอีกครั้ง',
                tone: Tone.yellow,
                icon: Icons.schedule,
              ),
            const SizedBox(height: 12),
            PrimaryButton(label: 'เข้าสู่ระบบ', loading: _loading, onPressed: _submit),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
