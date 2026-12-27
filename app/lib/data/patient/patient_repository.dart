import '../../models/device.dart';
import '../../models/patient.dart';

/// คำสั่งเกี่ยวกับผู้ป่วย
abstract interface class PatientRepository {
  /// ผู้ป่วยที่ฉันดูแล
  Future<List<Patient>> list();

  Future<Patient> byId(int id);

  /// เพิ่มผู้ป่วย จะผูกบอร์ดไปพร้อมกันเลยก็ได้ คืนผู้ป่วยที่มี id แล้ว
  /// deviceName คือจุดติดตั้ง เช่น หัวเตียงห้อง A-301
  Future<Patient> create(Patient patient, {Device? device, String deviceName = ''});

  /// บันทึกทับทุกช่องของผู้ป่วยคนนี้ ไม่แตะบอร์ดและผู้ดูแล
  /// ช่องที่ฟอร์มไม่มีให้ส่งค่าเดิมมาด้วย เช่น A03 ไม่มีชื่อและเบอร์ญาติ
  Future<void> update(Patient patient);

  Future<void> delete(int id);

  Future<void> bindDevice(int patientId, Device device, {required String deviceName});

  Future<void> unbindDevice(int patientId, int deviceId);

  // ด้านล่างใช้ได้เฉพาะผู้ดูแลระบบ

  /// ผู้ป่วยทุกคนในระบบ
  Future<List<Patient>> listAll();

  Future<void> adminDelete(int id);

  /// ตั้งรายชื่อผู้ดูแลใหม่ทั้งชุด คนที่ไม่อยู่ในรายการจะถูกเอาออก
  Future<void> assign(Patient patient, List<int> caregiverIds);
}
