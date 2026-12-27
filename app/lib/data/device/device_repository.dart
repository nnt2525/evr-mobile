import '../../models/device.dart';

/// คำสั่งเกี่ยวกับบอร์ดไมค์
abstract interface class DeviceRepository {
  /// บอร์ดของผู้ป่วยที่ฉันดูแล
  Future<List<Device>> list();

  /// บอร์ดที่ออนไลน์และยังไม่ผูกกับใคร
  Future<List<Device>> available();

  // ด้านล่างใช้ได้เฉพาะผู้ดูแลระบบ

  /// ทุกบอร์ดในระบบ
  Future<List<Device>> listAll();

  Future<Device> byId(int id);

  /// ลงทะเบียนบอร์ดใหม่ MAC ซ้ำจะโยน AppException 409
  Future<Device> register({required String mac, required String name, required String zone});

  Future<void> update(int id, {String? name, String? zone, bool? isActive});

  Future<void> delete(int id);
}
