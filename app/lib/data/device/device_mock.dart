import '../../models/device.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'device_repository.dart';

/// บอร์ดไมค์จำลอง
class DeviceMock implements DeviceRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<List<Device>> list() async {
    await _store.wait();
    final patientIds = _store.myPatients.map((row) => row['id']).toSet();
    return [
      for (final row in _store.devices)
        if (patientIds.contains(row['patient_id'])) _store.toDevice(row),
    ];
  }

  @override
  Future<List<Device>> available() async {
    await _store.wait();
    return [
      for (final row in _store.devices)
        if (row['patient_id'] == null && row['status'] == 'online') _store.toDevice(row),
    ];
  }

  @override
  Future<List<Device>> listAll() async {
    await _store.wait();
    return _store.devices.map(_store.toDevice).toList();
  }

  @override
  Future<Device> byId(int id) async {
    await _store.wait();
    return _store.toDevice(_store.byId(_store.devices, id));
  }

  @override
  Future<Device> register({required String mac, required String name, required String zone}) async {
    await _store.wait();
    if (!RegExp(r'^([0-9A-F]{2}:){5}[0-9A-F]{2}$').hasMatch(mac)) {
      throw const AppException(
        'รูปแบบ MAC Address ไม่ถูกต้อง (ต้องเป็น AA:BB:CC:DD:EE:FF)',
        statusCode: 400,
      );
    }
    if (_store.devices.any((row) => row['mac'] == mac)) {
      throw const AppException('อุปกรณ์นี้ (MAC Address) ถูกลงทะเบียนในระบบแล้ว', statusCode: 409);
    }
    final row = <String, dynamic>{
      'id': _store.nextId(_store.devices),
      'mac': mac,
      'name': name,
      'zone': zone,
      'patient_id': null,
      'status': 'offline', // ยังไม่ได้เสียบไฟ จึงยังไม่ออนไลน์และยังไม่เปิดใช้งาน
      'is_active': false,
      'registered_days_ago': 0,
    };
    _store.devices.add(row);
    dataChanges.notify();
    return _store.toDevice(row);
  }

  @override
  Future<void> update(int id, {String? name, String? zone, bool? isActive}) async {
    await _store.wait();
    final row = _store.byId(_store.devices, id);
    row['name'] = name ?? row['name'];
    row['zone'] = zone ?? row['zone'];
    row['is_active'] = isActive ?? row['is_active'];
    dataChanges.notify();
  }

  @override
  Future<void> delete(int id) async {
    await _store.wait();
    _store.devices.remove(_store.byId(_store.devices, id));
    dataChanges.notify();
  }
}
