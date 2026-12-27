import '../../models/admin_summary.dart';
import '../../models/alert_event.dart';
import '../../models/device.dart';
import '../../models/response_report.dart';
import '../../utils/format.dart';
import '../mock_store.dart';
import 'admin_repository.dart';

/// ตัวเลขทั้งระบบจำลอง คำนวณจากข้อมูลจำลองชุดเดียวกับหน้าอื่น
class AdminMock implements AdminRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<AdminSummary> summary() async {
    await _store.wait();
    final users = _store.users.map(_store.toUser);
    final patients = _store.patients.map(_store.toPatient);
    final devices = _store.devices.map(_store.toDevice);
    final alerts = _store.myAlerts;
    int countOf(DeviceStatus status) => devices.where((device) => device.status == status).length;

    return AdminSummary(
      caregivers: users.where((user) => !user.isAdmin).length,
      admins: users.where((user) => user.isAdmin).length,
      patients: patients.length,
      unassignedPatients: patients.where((patient) => patient.caregivers.isEmpty).length,
      devices: devices.length,
      onlineDevices: countOf(DeviceStatus.online),
      offlineDevices: countOf(DeviceStatus.offline),
      inactiveDevices: countOf(DeviceStatus.inactive),
      alertsToday: alerts.where((alert) => isSameDay(alert.createdAt, DateTime.now())).length,
      unresolvedAlerts: alerts.where((alert) => !alert.isResolved).length,
      attention: [
        for (final device in devices)
          if (device.status == DeviceStatus.offline)
            AttentionItem(
              kind: AttentionKind.boardOffline,
              title: 'บอร์ด${device.displayName} ออฟไลน์',
              subtitle: 'ตรวจไฟเลี้ยงและ WiFi',
              route: '/admin/device/${device.id}',
            ),
        for (final patient in patients)
          if (patient.caregivers.isEmpty)
            AttentionItem(
              kind: AttentionKind.noCaregiver,
              title: '${patient.name} ยังไม่มีผู้ดูแล',
              subtitle: 'ห้อง ${patient.room} · มอบหมายผู้ดูแล',
              route: '/admin/patient/${patient.id}/caregivers',
            ),
        for (final device in devices)
          if (_latestAlertOf(device, alerts)?.faultyMic case final side?)
            AttentionItem(
              kind: AttentionKind.micFault,
              title: 'ไมค์ข้าง$sideของบอร์ด${device.displayName} ผิดปกติ',
              subtitle: 'ซ้ายกับขวาต่างกันเกิน 15 dB',
              route: '/admin/device/${device.id}',
            ),
      ],
    );
  }

  @override
  Future<ResponseReport> responseTimes(DateTime month) async {
    await _store.wait();
    final alerts = [
      for (final alert in _store.myAlerts)
        if (alert.createdAt.year == month.year && alert.createdAt.month == month.month) alert,
    ];

    final byCaregiver = <CaregiverResponse>[];
    for (final user in _store.users) {
      final times = [
        for (final alert in alerts)
          if (alert.acknowledgedByName == user['name']) alert.responseTime!,
      ];
      if (times.isEmpty) continue;
      byCaregiver.add(
        CaregiverResponse(
          userId: user['id'],
          name: user['name'],
          count: times.length,
          average: averageDuration(times)!,
        ),
      );
    }
    byCaregiver.sort((a, b) => a.average.compareTo(b.average));

    return ResponseReport(
      total: alerts.length,
      waiting: alerts.where((alert) => alert.status == AlertStatus.waiting).length,
      average: averageDuration(alerts.map((alert) => alert.responseTime).nonNulls),
      byCaregiver: byCaregiver,
    );
  }

  /// เหตุล่าสุดของบอร์ดตัวนี้ (alerts เรียงใหม่สุดก่อนอยู่แล้ว)
  AlertEvent? _latestAlertOf(Device device, List<AlertEvent> alerts) =>
      alerts.where((alert) => alert.deviceMac == device.mac).firstOrNull;
}
