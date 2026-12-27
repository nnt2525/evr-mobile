import '../../models/device.dart';
import '../../models/patient.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'patient_repository.dart';

/// ผู้ป่วยจำลอง
class PatientMock implements PatientRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<List<Patient>> list() async {
    await _store.wait();
    _store.lastSyncedAt = DateTime.now();
    return _store.myPatients.map(_store.toPatient).toList();
  }

  @override
  Future<Patient> byId(int id) async {
    await _store.wait();
    return _store.toPatient(_myRow(id));
  }

  @override
  Future<Patient> create(Patient patient, {Device? device, String deviceName = ''}) async {
    await _store.wait();
    if (device != null) _checkFree(device);
    final row = <String, dynamic>{
      'id': _store.nextId(_store.patients),
      'caregiver_ids': <dynamic>[_store.currentUserId], // คนเพิ่มเป็นผู้ดูแลคนแรก
      ..._fields(patient),
    };
    _store.patients.add(row);
    if (device != null) _bind(row['id'], device, deviceName);
    dataChanges.notify();
    return _store.toPatient(row);
  }

  @override
  Future<void> update(Patient patient) async {
    await _store.wait();
    _myRow(patient.id).addAll(_fields(patient));
    dataChanges.notify();
  }

  @override
  Future<void> delete(int id) async {
    await _store.wait();
    _myRow(id); // ตรวจว่าเป็นผู้ป่วยของฉันก่อน
    _remove(id);
  }

  @override
  Future<void> bindDevice(int patientId, Device device, {required String deviceName}) async {
    await _store.wait();
    _myRow(patientId);
    _checkFree(device);
    _bind(patientId, device, deviceName);
    dataChanges.notify();
  }

  @override
  Future<void> unbindDevice(int patientId, int deviceId) async {
    await _store.wait();
    _myRow(patientId);
    _store.byId(_store.devices, deviceId)['patient_id'] = null;
    dataChanges.notify();
  }

  @override
  Future<List<Patient>> listAll() async {
    await _store.wait();
    return _store.patients.map(_store.toPatient).toList();
  }

  @override
  Future<void> adminDelete(int id) async {
    await _store.wait();
    _remove(id);
  }

  @override
  Future<void> assign(Patient patient, List<int> caregiverIds) async {
    await _store.wait();
    _store.byId(_store.patients, patient.id)['caregiver_ids'] = <dynamic>[...caregiverIds];
    dataChanges.notify();
  }

  MockRow _myRow(int id) {
    final row = _store.byId(_store.patients, id);
    if (_store.myPatients.contains(row)) return row;
    throw const AppException('ไม่มีสิทธิ์ดูผู้ป่วยคนนี้', statusCode: 403);
  }

  Map<String, dynamic> _fields(Patient patient) => {
    'name': patient.name,
    'age': patient.age,
    'gender': patient.gender,
    'room': patient.room,
    'condition': patient.condition,
    'relative_name': patient.relativeName,
    'relative_phone': patient.relativePhone,
  };

  /// ผูกได้เฉพาะบอร์ดที่ออนไลน์และยังว่าง
  void _checkFree(Device device) {
    final row = _store.byId(_store.devices, device.id);
    if (row['patient_id'] == null && row['status'] == 'online') return;
    throw const AppException(
      'บอร์ดนี้ไม่พร้อมใช้งาน กรุณากดรีเฟรชแล้วเลือกใหม่',
      statusCode: 400,
      field: 'boardId',
    );
  }

  void _bind(int patientId, Device device, String deviceName) {
    _store.byId(_store.devices, device.id)
      ..['patient_id'] = patientId
      ..['name'] = deviceName;
  }

  /// ลบผู้ป่วยพร้อมข้อมูลของคนนั้น ส่วนบอร์ดกลับไปว่างให้คนอื่นใช้ต่อได้
  void _remove(int id) {
    _store.patients.removeWhere((row) => row['id'] == id);
    for (final table in [_store.alerts, _store.careNotes, _store.rounds]) {
      table.removeWhere((row) => row['patient_id'] == id);
    }
    for (final device in _store.devices) {
      if (device['patient_id'] == id) device['patient_id'] = null;
    }
    dataChanges.notify();
  }
}
