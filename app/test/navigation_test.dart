import 'package:evr/pages/admin/a01_admin_home_page.dart';
import 'package:evr/pages/alerts/c01_dashboard_page.dart';
import 'package:evr/pages/alerts/c03_alert_detail_page.dart';
import 'package:evr/pages/auth/g01_login_page.dart';
import 'package:evr/pages/dev_pages_page.dart';
import 'package:evr/pages/patients/c06_patients_page.dart';
import 'package:evr/services/notification_service.dart';
import 'package:evr/services/push_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// ใครไปหน้าไหนได้ ปุ่ม Back ทำงานไหม และแตะแจ้งเตือนแล้วไปถูกหน้าไหม
void main() {
  /// แอปบอก Android ไว้ล่าสุดว่าจะจัดการปุ่ม Back เองไหม ถ้าไม่ Android จะปิดแอปทันทีโดยไม่ถาม
  var appHandlesBack = false;

  setUp(() async {
    await resetApp();
    appHandlesBack = false;
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed); // แอปเปิดอยู่บนจอ
    binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
        appHandlesBack = call.arguments as bool;
      }
      return null;
    });
  });

  /// กดปุ่ม Back ของ Android
  Future<void> pressBack(WidgetTester tester) async {
    expect(appHandlesBack, isTrue, reason: 'Back จะปิดแอปแทนที่จะย้อนหน้า');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  /// ปุ่มบนแถบเมนูล่าง หาเฉพาะในแถบ เพราะในหน้าอาจมีคำเดียวกัน เช่น การ์ด "ผู้ป่วย" ในหน้า A01
  Finder menuTab(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('ยังไม่ล็อกอิน เปิดหน้าอื่นไม่ได้', (tester) async {
    await openApp(tester);
    routerOf(tester).go('/patients');
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('ผู้ดูแลเข้าหน้าของผู้ดูแลระบบไม่ได้', (tester) async {
    await openApp(tester, email: caregiverEmail);
    routerOf(tester).go('/admin/users');
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('ผู้ดูแลระบบไม่มีแท็บของผู้ดูแล', (tester) async {
    await openApp(tester, email: adminEmail);
    routerOf(tester).go('/home');
    await tester.pumpAndSettle();
    expect(find.byType(AdminHomePage), findsOneWidget);
  });

  testWidgets('Back จากหน้าลูกกลับหน้าเดิม และ Back จากแท็บอื่นกลับแท็บแรก', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await tester.tap(menuTab('ผู้ป่วย'));
    await tester.pumpAndSettle();
    expect(find.byType(PatientsPage), findsOneWidget);

    routerOf(tester).push('/patient/1');
    await tester.pumpAndSettle();
    await pressBack(tester);
    expect(find.byType(PatientsPage), findsOneWidget);

    await pressBack(tester);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(appHandlesBack, isFalse, reason: 'Back ที่แท็บแรกต้องออกจากแอปได้');
  });

  testWidgets('Back จากแท็บที่เพิ่งเปิดครั้งแรก กลับแท็บแรก ไม่ปิดแอป', (tester) async {
    await openApp(tester, email: adminEmail);
    for (final tab in ['ผู้ป่วย', 'อุปกรณ์', 'ผู้ใช้', 'บัญชี']) {
      await tester.tap(menuTab(tab));
      await tester.pumpAndSettle();
      await pressBack(tester);
      expect(find.byType(AdminHomePage), findsOneWidget);
    }
  });

  testWidgets('แตะแจ้งเตือนตอนยังไม่ล็อกอิน เปิดหน้านั้นหลังล็อกอิน แล้ว Back กลับหน้าแรก', (
    tester,
  ) async {
    final auth = await openApp(tester);
    NotificationService.instance.onTap!('/alert/5');
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.runAsync(() => auth.login(caregiverEmail, passwordOf(caregiverEmail)));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDetailPage), findsOneWidget);

    await pressBack(tester);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  test('ข้อมูลที่แนบมากับ Push พาไปถูกหน้า (ตารางใน docs/api.md)', () {
    expect(PushService.routeFor({'type': 'emergency', 'alert_id': '40'}), '/alert/40/live');
    expect(PushService.routeFor({'type': 'resolved', 'alert_id': '40'}), '/alert/40');
    expect(PushService.routeFor({'type': 'device', 'patient_id': '3'}), '/patient/3');
    expect(
      PushService.routeFor({'type': 'announcement', 'announcement_id': '2'}),
      '/notifications?announcement=2',
    );
    expect(PushService.routeFor({}), '/notifications');
  });

  testWidgets('กดค้างที่แถบเมนูล่าง เปิดหน้ารวมลิงก์ทุกหน้า', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await tester.longPress(menuTab('ประวัติ'));
    await tester.pumpAndSettle();
    expect(find.byType(DevPagesPage), findsOneWidget);
  });

  testWidgets('ลิงก์ที่ไม่มีในแอป ขึ้นว่าไม่พบ และกลับหน้าหลักได้', (tester) async {
    await openApp(tester, email: caregiverEmail);
    routerOf(tester).push('/no-such-page');
    await tester.pumpAndSettle();
    expect(find.text('ไม่พบหน้านี้'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'กลับหน้าหลัก'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });
}
