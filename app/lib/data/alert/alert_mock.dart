import 'dart:math';

import '../../models/alert_event.dart';
import '../../utils/format.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'alert_repository.dart';

/// เหตุฉุกเฉินจำลอง
class AlertMock implements AlertRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<List<AlertEvent>> active() async {
    await _store.wait();
    return _store.myAlerts.where((alert) => !alert.isResolved).toList();
  }

  @override
  Future<List<AlertEvent>> history({DateTime? from, DateTime? to}) async {
    await _store.wait();
    _store.lastSyncedAt = DateTime.now();
    // เทียบเฉพาะวันที่ ไม่สนเวลา วันแรกและวันสุดท้ายจึงได้เต็มวัน
    bool inRange(AlertEvent alert) {
      final day = dateKey(alert.createdAt);
      if (from != null && day.compareTo(dateKey(from)) < 0) return false;
      if (to != null && day.compareTo(dateKey(to)) > 0) return false;
      return true;
    }

    return _store.myAlerts.where(inRange).toList();
  }

  @override
  Future<AlertEvent> detail(int id) async {
    await _store.wait();
    return _store.toAlert(_myRow(id));
  }

  @override
  Future<void> acknowledge(int id) async {
    await _store.wait();
    final row = _myRow(id);
    final alert = _store.toAlert(row);
    if (alert.acknowledgedByName != null) {
      final time = timeText(alert.acknowledgedAt!);
      throw AppException(
        '${alert.acknowledgedByName} รับทราบไปแล้วเมื่อ $time น.',
        statusCode: 409,
      );
    }
    row['acknowledged_by'] = _store.currentUserId;
    row['ack_after_seconds'] = _secondsSince(alert.createdAt);
    dataChanges.notify();
  }

  @override
  Future<void> resolve(
    int id, {
    required String result,
    required String finding,
    required String action,
  }) async {
    await _store.wait();
    final row = _myRow(id);
    row['resolved_by'] = _store.currentUserId;
    row['resolved_after_seconds'] = max<int>(
      _secondsSince(row['at']),
      row['ack_after_seconds'] ?? 0, // ปิดเหตุก่อนรับทราบไม่ได้
    );
    row['result'] = result;
    row['finding'] = finding;
    row['action'] = action;
    dataChanges.notify();
  }

  @override
  Future<DateTime?> lastSyncedAt() async => _store.lastSyncedAt;

  /// แถวของเหตุที่ฉันมีสิทธิ์เห็น
  MockRow _myRow(int id) {
    final row = _store.byId(_store.alerts, id);
    if (!_store.myPatients.any((patient) => patient['id'] == row['patient_id'])) {
      throw const AppException('ไม่มีสิทธิ์ดูเหตุนี้', statusCode: 403);
    }
    return row;
  }

  /// ผ่านไปกี่วินาทีตั้งแต่เกิดเหตุ
  /// เหตุจำลองของวันนี้อยู่ที่ 14:27 และ 14:32 ถ้าเปิดแอปก่อนเวลานั้นจะติดลบ ให้นับเป็น 1 นาทีแทน
  int _secondsSince(DateTime time) => max(60, DateTime.now().difference(time).inSeconds);
}
