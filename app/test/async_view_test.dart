import 'package:evr/data/app_exception.dart';
import 'package:evr/data/data_changes.dart';
import 'package:evr/theme.dart';
import 'package:evr/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// AsyncView แสดงถูกทุกสภาพ และไม่ทำข้อมูลหรือข้อความที่พิมพ์ค้างหาย
void main() {
  Future<void> show(WidgetTester tester, Widget body) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: body),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('โหลดใหม่ไม่สำเร็จ ข้อมูลเดิมและข้อความที่พิมพ์ค้างยังอยู่', (tester) async {
    var online = true;
    await show(
      tester,
      AsyncView(
        load: () async => online ? 'ข้อมูลเดิม' : throw const AppException('ไม่มีอินเทอร์เน็ต'),
        builder: (context, data) => ListView(children: [Text(data), const TextField()]),
      ),
    );
    await tester.enterText(find.byType(TextField), 'พิมพ์ค้างไว้');

    online = false;
    dataChanges.notify();
    await tester.pumpAndSettle();
    expect(find.textContaining('โหลดข้อมูลล่าสุดไม่ได้'), findsOneWidget);
    expect(find.text('ข้อมูลเดิม'), findsOneWidget);
    expect(find.text('พิมพ์ค้างไว้'), findsOneWidget);

    online = true;
    dataChanges.notify();
    await tester.pumpAndSettle();
    expect(find.textContaining('โหลดข้อมูลล่าสุดไม่ได้'), findsNothing);
    expect(find.text('พิมพ์ค้างไว้'), findsOneWidget);
  });

  testWidgets('โค้ดของหน้าผิด test ต้องไม่ผ่าน ไม่ใช่เงียบไป', (tester) async {
    await show(
      tester,
      AsyncView<String>(
        load: () async => throw StateError('โค้ดผิด'),
        builder: (context, data) => Text(data),
      ),
    );
    expect(tester.takeException(), isStateError);
    expect(find.text('ลองใหม่'), findsOneWidget);
  });

  testWidgets('อยู่ใน ListView อีกที ก็แสดงได้ทั้งตอนว่างและตอนผิดพลาด', (tester) async {
    await show(
      tester,
      ListView(
        children: [
          AsyncView(
            load: () async => <String>[],
            isEmpty: (items) => items.isEmpty,
            empty: const Text('ไม่มีบอร์ดว่าง'),
            builder: (context, items) => Text('${items.length}'),
          ),
          AsyncView<String>(
            load: () async => throw const AppException('ไม่มีอินเทอร์เน็ต'),
            builder: (context, data) => Text(data),
          ),
        ],
      ),
    );
    expect(find.text('ไม่มีบอร์ดว่าง'), findsOneWidget);
    expect(find.text('ไม่มีอินเทอร์เน็ต'), findsOneWidget);
  });
}
