import 'package:evr/data/app_exception.dart';
import 'package:evr/data/auth/auth_mock.dart';
import 'package:evr/data/repos.dart';
import 'package:evr/models/app_user.dart';
import 'package:evr/pages/alerts/c01_dashboard_page.dart';
import 'package:evr/pages/auth/g01_login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// เซิร์ฟเวอร์ที่ตอบไม่สำเร็จตอนแอปถามว่าบัตรผ่านเดิมยังใช้ได้ไหม
class _FailingAuth extends AuthMock {
  _FailingAuth(this.error);

  final AppException error;

  @override
  Future<AppUser?> restoreSession() async => throw error;
}

const _noInternet = AppException('เชื่อมต่อเซิร์ฟเวอร์ไม่ได้');
const _expired = AppException('กรุณาเข้าสู่ระบบใหม่', statusCode: 401);

/// เปิดแอปใหม่ทั้งที่เคยล็อกอินไว้แล้ว ต้องไปหน้าไหน
void main() {
  setUp(resetApp);
  tearDown(() => Repos.auth = AuthMock());

  /// ปิดแอป แล้วเปิดใหม่ตอนที่เซิร์ฟเวอร์ตอบแบบนี้
  Future<void> reopenApp(WidgetTester tester, AppException error) async {
    await tester.pumpWidget(const SizedBox());
    Repos.auth = _FailingAuth(error);
    await openApp(tester);
  }

  testWidgets('ไม่มีเน็ต เข้าแอปด้วยคนเดิม จะได้ดูข้อมูลที่เก็บในเครื่องได้', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await reopenApp(tester, _noInternet);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('บัตรผ่านหมดอายุ กลับไปหน้าเข้าสู่ระบบและบอกเหตุผล', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await reopenApp(tester, _expired);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.textContaining('หมดเวลาใช้งานแล้ว'), findsOneWidget);
  });

  testWidgets('ออกจากระบบไปแล้ว ไม่มีเน็ตก็ต้องล็อกอินใหม่', (tester) async {
    final auth = await openApp(tester, email: caregiverEmail);
    await tester.runAsync(auth.logout);
    await reopenApp(tester, _noInternet);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
