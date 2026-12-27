import 'package:evr/pages/page_info.dart';
import 'package:evr/state/page_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// เปิดทุกหน้าของแอปด้วยข้อมูลจำลอง ทั้งจอเล็กจอใหญ่ และตัวอักษรปกติกับใหญ่ 1.3 เท่า
/// ถ้ามี error หรือเนื้อหาล้นจอ (แถบเหลืองดำ) test ของหน้านั้นจะไม่ผ่าน
void main() {
  setUp(resetApp);

  for (final size in const [Size(360, 640), Size(412, 915)]) {
    for (final textScale in const [1.0, 1.3]) {
      group('จอ ${size.width.toInt()}×${size.height.toInt()} ตัวอักษร $textScale เท่า', () {
        for (final (code, route) in _routes) {
          testWidgets('$code $route', (tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = size;
            tester.platformDispatcher.textScaleFactorTestValue = textScale;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

            await openApp(tester, email: _accountFor(route));
            final router = routerOf(tester);
            isTab(route) ? router.go(route) : router.push(route);
            await tester.pumpAndSettle();

            expect(router.state.uri.toString(), route, reason: 'ถูกพาไปหน้าอื่น');
            await _scrollToEnd(tester);
          });
        }
      });
    }
  }
}

/// ทุกลิงก์ที่ต้องเปิดได้ เป็นคู่ (รหัสหน้า, route)
final _routes = [
  for (final page in allPages)
    for (final route in page.paths) (page.code, route),
  ('รวมลิงก์', '/dev/pages'),
];

/// หน้านี้ต้องเปิดด้วยบัญชีไหน
String? _accountFor(String route) {
  if (publicPaths.contains(route)) return null;
  return route.startsWith('/admin') ? adminEmail : caregiverEmail;
}

/// เลื่อนลงจนสุด ส่วนที่อยู่ใต้จอจะได้ถูกวาดและตรวจด้วย
Future<void> _scrollToEnd(WidgetTester tester) async {
  // เอาเฉพาะที่เลื่อนขึ้นลง เพราะช่องพิมพ์กับแถบวันก็นับเป็น Scrollable แต่เลื่อนซ้ายขวา
  final lists = find
      .byWidgetPredicate((widget) => widget is Scrollable && widget.axis == Axis.vertical)
      .hitTestable();
  if (lists.evaluate().isEmpty) return;
  for (var i = 0; i < 10; i++) {
    await tester.drag(lists.first, const Offset(0, -400), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
}
