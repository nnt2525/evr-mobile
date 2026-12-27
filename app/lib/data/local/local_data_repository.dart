import '../../models/local_data.dart';

/// ข้อมูลที่เก็บไว้ในเครื่องและงานที่รอส่ง (หน้า C19)
abstract interface class LocalDataRepository {
  Future<LocalDataSummary> summary();

  /// งานที่รอส่ง เก่าสุดก่อน เพราะต้องส่งตามลำดับ
  Future<List<PendingAction>> pendingActions();

  /// ลองส่งทุกงานอีกครั้ง คืนจำนวนที่ส่งสำเร็จ
  Future<int> retryPending();
}
