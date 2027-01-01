import 'package:evr/data/mock_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// หน้า C06 ค้นหา กรอง และกดไปหน้าอื่นได้ถูกไหม
void main() {
  setUp(resetApp);

  Future<void> openPatients(WidgetTester tester) async {
    await openApp(tester, email: caregiverEmail);
    routerOf(tester).go('/patients');
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  testWidgets('แสดงจำนวนในตัวกรองและจำนวนผู้ป่วย', (tester) async {
    await openPatients(tester);
    expect(find.text('ทั้งหมด (5)'), findsOneWidget);
    expect(find.text('มีเหตุค้าง (2)'), findsOneWidget);
    expect(find.text('อุปกรณ์ออฟไลน์ (2)'), findsOneWidget);
    expect(find.text('ผู้ป่วยที่ได้รับมอบหมาย 5 ราย'), findsOneWidget);
  });

  testWidgets('ค้นหาด้วยชื่อ ห้อง และ MAC ตัวพิมพ์เล็กก็เจอ', (tester) async {
    await openPatients(tester);
    for (final text in ['มานี', 'b-205', 'aa:bb:cc:dd:ee:02']) {
      await search(tester, text);
      expect(find.text('นางสาวมานี สุขใจ'), findsOneWidget, reason: text);
      expect(find.text('นายสมชาย ใจดี'), findsNothing, reason: text);
    }
  });

  testWidgets('ค้นไม่เจอมีข้อความบอก ล้างคำค้นแล้วกลับมาครบ', (tester) async {
    await openPatients(tester);
    await search(tester, 'ไม่มีคนนี้');
    expect(find.text('ไม่พบผู้ป่วยที่ตรงกับการค้นหา'), findsOneWidget);

    await tester.tap(find.byTooltip('ล้างคำค้น'));
    await tester.pumpAndSettle();
    expect(find.text('นายสมชาย ใจดี'), findsOneWidget);
  });

  testWidgets('กรองอุปกรณ์ออฟไลน์ เหลือเฉพาะคนที่บอร์ดออฟไลน์', (tester) async {
    await openPatients(tester);
    await tester.tap(find.text('อุปกรณ์ออฟไลน์ (2)'));
    await tester.pumpAndSettle();
    expect(find.text('นายวิชัย ศรีสุข'), findsOneWidget);
    expect(find.text('นายสมชาย ใจดี'), findsNothing);
  });

  testWidgets('มีเหตุค้างสองเหตุ นับเป็นผู้ป่วยคนเดียว', (tester) async {
    final store = MockStore.instance;
    for (final alert in store.alerts) {
      alert['resolved_after_seconds'] = alert['patient_id'] == 1 ? null : 60;
    }
    await openPatients(tester);
    await tester.tap(find.text('มีเหตุค้าง (1)'));
    await tester.pumpAndSettle();
    expect(find.text('นายสมชาย ใจดี'), findsOneWidget);
    expect(find.text('นางสาวมานี สุขใจ'), findsNothing);
  });

  testWidgets('กดการ์ดแล้วไปหน้าของผู้ป่วยคนนั้น', (tester) async {
    await openPatients(tester);
    await tester.tap(find.text('นางสาวมานี สุขใจ'));
    await tester.pumpAndSettle();
    expect(routerOf(tester).state.uri.path, '/patient/2');
  });
}
