import 'package:evr/app.dart';
import 'package:evr/data/mock_store.dart';
import 'package:evr/state/auth_state.dart';
import 'package:evr/state/settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ตัวช่วยที่ test หลายไฟล์ใช้ร่วมกัน

const caregiverEmail = 'duangjai@example.com';
const adminEmail = 'somporn@example.com';

/// เริ่มใหม่ทุก test: ข้อมูลจำลองกลับเป็นค่าเริ่มต้น และยังไม่มีใครล็อกอิน เรียกใน setUp
Future<void> resetApp() async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  MockStore.instance.delay = Duration.zero;
  await MockStore.instance.reset();
}

/// รหัสผ่านของบัญชีทดลอง อ่านจากไฟล์ข้อมูลจำลอง
String passwordOf(String email) =>
    MockStore.instance.accounts.firstWhere((row) => row['email'] == email)['password'];

/// เปิดแอปทั้งตัว email เป็น null = ยังไม่ล็อกอิน
Future<AuthState> openApp(WidgetTester tester, {String? email}) async {
  // runAsync ให้ส่วนที่คุยกับโทรศัพท์ทำงานด้วยเวลาจริง ไม่ใช่เวลาจำลองของ test
  final (settings, auth) = (await tester.runAsync(() async {
    final settings = await SettingsState.load();
    final auth = AuthState(settings);
    await auth.init();
    if (email != null) await auth.login(email, passwordOf(email));
    return (settings, auth);
  }))!;
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const EvrApp(),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

/// ตัวเปลี่ยนหน้าของแอปที่เปิดอยู่
GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first));
