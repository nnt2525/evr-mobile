import 'package:evr/data/mock_store.dart';
import 'package:evr/pages/admin/a01_admin_home_page.dart';
import 'package:evr/pages/alerts/c01_dashboard_page.dart';
import 'package:evr/pages/auth/g01_login_page.dart';
import 'package:evr/pages/auth/g03_verify_email_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// หน้า G01 ทำงานถูกไหม ใช้เป็นตัวอย่างการเขียน test ของหน้าอื่น
void main() {
  setUp(resetApp);

  /// พิมพ์อีเมลกับรหัสผ่าน แล้วกดปุ่มเข้าสู่ระบบ
  Future<void> submit(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.tap(find.widgetWithText(FilledButton, 'เข้าสู่ระบบ'));
    await tester.pumpAndSettle();
  }

  testWidgets('ไม่กรอกอะไรเลย ขึ้นข้อความเตือนใต้ช่อง', (tester) async {
    await openApp(tester);
    await submit(tester, '', '');
    expect(find.text('กรุณากรอกอีเมล'), findsOneWidget);
    expect(find.text('กรุณากรอกรหัสผ่าน'), findsOneWidget);
  });

  testWidgets('รหัสผ่านผิด อยู่หน้าเดิมและบอกสาเหตุ', (tester) async {
    await openApp(tester);
    await submit(tester, caregiverEmail, 'wrong-password');
    expect(find.text('อีเมลหรือรหัสผ่านไม่ถูกต้อง'), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('ผู้ดูแลไปแดชบอร์ด ออกจากระบบแล้วกลับมาหน้านี้', (tester) async {
    final auth = await openApp(tester);
    await submit(tester, caregiverEmail, passwordOf(caregiverEmail));
    expect(find.byType(DashboardPage), findsOneWidget);

    await tester.runAsync(auth.logout);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('ผู้ดูแลระบบไปหน้าภาพรวมระบบ', (tester) async {
    await openApp(tester);
    await submit(tester, adminEmail, passwordOf(adminEmail));
    expect(find.byType(AdminHomePage), findsOneWidget);
  });

  testWidgets('ยังไม่ยืนยันอีเมล ไปหน้า G03 พร้อมอีเมลที่กรอก', (tester) async {
    await openApp(tester);
    final store = MockStore.instance;
    store.byId(store.users, 2)['is_verified'] = false;
    await submit(tester, caregiverEmail, passwordOf(caregiverEmail));
    final page = tester.widget<VerifyEmailPage>(find.byType(VerifyEmailPage));
    expect(page.email, caregiverEmail);
  });
}
