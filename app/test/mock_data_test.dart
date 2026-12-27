import 'dart:io';

import 'package:evr/data/app_exception.dart';
import 'package:evr/data/mock_store.dart';
import 'package:evr/data/repos.dart';
import 'package:evr/models/device.dart';
import 'package:evr/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// ตัวเลขสรุปที่ต้องได้จากข้อมูลจำลอง ตรงกับที่ออกแบบไว้ใน mockup
/// ถ้าแก้ docs/mock_data.json แล้ว test นี้ไม่ผ่าน แปลว่าตัวเลขในหน้าจอจะไม่ตรงกับภาพแล้ว
void main() {
  setUp(resetApp);

  testWidgets('ผู้ดูแล: ผู้ป่วย 5 คน บอร์ดออนไลน์ 3 จาก 5 เหตุยังไม่ปิด 2', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await tester.runAsync(() async {
      expect(await Repos.patient.list(), hasLength(5));

      final devices = await Repos.device.list();
      expect(devices, hasLength(5));
      expect(devices.where((device) => device.status == DeviceStatus.online), hasLength(3));

      expect(await Repos.alert.active(), hasLength(2));
      expect(await Repos.inbox.unreadCount(), 2);
    });
  });

  testWidgets('เวลาตอบสนองเฉลี่ย 30 วันล่าสุด 1.3 นาที', (tester) async {
    await openApp(tester, email: caregiverEmail);
    await tester.runAsync(() async {
      final monthAgo = DateTime.now().subtract(const Duration(days: 30));
      final alerts = await Repos.alert.history(from: monthAgo);
      expect(alerts, hasLength(6));

      final average = averageDuration(alerts.map((alert) => alert.responseTime).nonNulls);
      expect(minutesText(average!), '1.3 นาที');
    });
  });

  testWidgets('ผู้ดูแลระบบ: เห็นทั้งระบบ และเรื่องที่ต้องจัดการ 4 เรื่อง', (tester) async {
    await openApp(tester, email: adminEmail);
    await tester.runAsync(() async {
      final summary = await Repos.admin.summary();
      expect((summary.users, summary.caregivers, summary.admins), (5, 4, 1));
      expect((summary.patients, summary.unassignedPatients), (6, 1));
      expect((summary.onlineDevices, summary.devices), (5, 8));
      expect((summary.offlineDevices, summary.inactiveDevices), (2, 1));
      expect((summary.alertsToday, summary.unresolvedAlerts), (2, 2));
      // บอร์ดออฟไลน์ 2 ผู้ป่วยไม่มีผู้ดูแล 1 ไมค์ผิดปกติ 1
      expect(summary.attention, hasLength(4));
    });
  });

  test('เปิดแอปกี่โมงก็ไม่มีเรื่องที่ยังไม่เกิด และลำดับก่อนหลังเหมือนเดิม', () {
    final store = MockStore.instance;
    final tables = [
      store.alerts,
      store.careNotes,
      store.announcements,
      store.inbox,
      store.pendingActions,
    ];
    final todayRows = [
      for (final table in tables)
        for (final row in table)
          if ((row['days_ago'] ?? 0) == 0) row,
    ]..sort((a, b) => (a['time'] as String).compareTo(b['time']));

    for (final (hour, minute) in const [(0, 1), (6, 30), (12, 0), (14, 44), (14, 45), (23, 59)]) {
      final now = DateTime(2027, 1, 8, hour, minute);
      var previous = DateTime(2027, 1, 8);
      for (final row in todayRows) {
        final time = MockStore.timeOf(row, now);
        expect(time.isBefore(previous), isFalse, reason: 'ลำดับสลับตอน $now');
        expect(time.isAfter(now), isFalse, reason: 'อยู่ในอนาคตตอน $now');
        previous = time;
      }
    }
  });

  test('ผู้ดูแลคนอื่นไม่เห็นข้อมูลในเครื่องของดวงใจ และเปิดบันทึกของผู้ป่วยคนอื่นไม่ได้', () async {
    final store = MockStore.instance;
    final other = store.users.firstWhere(
      (user) =>
          user['role'] == 'caregiver' &&
          !(store.patients.first['caregiver_ids'] as List).contains(user['id']),
    );
    store.signIn(store.toUser(other));

    expect(await Repos.inbox.list(), isEmpty);
    expect(await Repos.round.list(), isEmpty);
    expect(await Repos.localData.pendingActions(), isEmpty);
    expect(Repos.careNote.list(store.patients.first['id']), throwsA(isA<AppException>()));
  });

  testWidgets('ลบบัญชีผู้ดูแลแล้ว เหตุที่คนนั้นเคยช่วยยังบอกได้ว่ามีคนรับทราบ', (tester) async {
    await openApp(tester, email: adminEmail);
    await tester.runAsync(() async {
      for (final user in await Repos.user.caregivers()) {
        await Repos.user.adminDelete(user.id);
      }
      for (final alert in await Repos.alert.history()) {
        expect(alert.acknowledgedByName == null, alert.acknowledgedAt == null);
        expect(alert.resolvedByName == null, alert.resolvedAt == null);
      }
    });
  });

  test('ไฟล์ในแอปตรงกับ docs/mock_data.json', () {
    // แก้ที่ docs ก่อนเสมอ แล้วคัดลอกมา: Copy-Item docs\mock_data.json app\assets\mock\
    final inApp = File('assets/mock/mock_data.json').readAsStringSync();
    expect(inApp, File('../docs/mock_data.json').readAsStringSync());
  });
}
