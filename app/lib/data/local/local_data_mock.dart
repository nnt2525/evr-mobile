import '../../models/local_data.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'local_data_repository.dart';

/// ข้อมูลในเครื่องจำลอง
class LocalDataMock implements LocalDataRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<LocalDataSummary> summary() async {
    await _store.wait();
    final monthAgo = DateTime.now().subtract(const Duration(days: 30));
    return LocalDataSummary(
      lastSyncedAt: _store.lastSyncedAt,
      patientCount: _store.myPatients.length,
      alertCount: _store.myAlerts.where((alert) => alert.createdAt.isAfter(monthAgo)).length,
      databaseBytes: _store.fileBytes,
      pendingCount: _store.mine(_store.pendingActions).length,
    );
  }

  @override
  Future<List<PendingAction>> pendingActions() async {
    await _store.wait();
    return [
      for (final row in _store.mine(_store.pendingActions))
        PendingAction(
          id: row['id'],
          type: row['type'],
          title: row['title'],
          subtitle: row['subtitle'],
          createdAt: row['at'],
        ),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<int> retryPending() async {
    await _store.wait();
    final rows = _store.mine(_store.pendingActions);
    rows.forEach(_store.pendingActions.remove); // ตัวจำลองส่งสำเร็จทุกงาน
    dataChanges.notify();
    return rows.length;
  }
}
