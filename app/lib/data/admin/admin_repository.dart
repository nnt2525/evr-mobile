import '../../models/admin_summary.dart';
import '../../models/response_report.dart';

/// ตัวเลขสรุปของทั้งระบบ ใช้ได้เฉพาะผู้ดูแลระบบ
abstract interface class AdminRepository {
  Future<AdminSummary> summary();

  /// เวลารับทราบเหตุของเดือนที่เลือก ใช้แค่ปีกับเดือนจากวันที่ที่ส่งมา
  Future<ResponseReport> responseTimes(DateTime month);
}
