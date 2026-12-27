import 'package:flutter/material.dart';

/// ชื่อช่องอยู่บน ช่องกรอกอยู่ล่าง ใช้กับทุกฟอร์มในแอป
///
/// LabeledField(
///   label: 'ห้อง',
///   child: TextFormField(controller: _room, validator: ...),
/// )
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// ช่องรหัสผ่าน มีปุ่มรูปตาให้กดดูรหัสที่พิมพ์
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.validator,
    this.hint,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.autofillHints = const [AutofillHints.password],
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String? hint;
  final TextInputAction textInputAction;

  /// ถูกเรียกเมื่อกดปุ่มเสร็จบนคีย์บอร์ด
  final VoidCallback? onSubmitted;

  /// ตั้งรหัสใหม่ให้ใช้ AutofillHints.newPassword แทน
  final Iterable<String> autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _hidden,
      enableSuggestions: false, // ไม่ให้คีย์บอร์ดจำรหัสผ่านไว้เป็นคำแนะนำ
      autocorrect: false,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: widget.hint,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
