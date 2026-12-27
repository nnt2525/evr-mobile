// ค่าตั้งค่าของแอป สองค่าแรกเปลี่ยนได้ตอนรันโดยไม่ต้องแก้โค้ด เช่น
//   flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=http://10.0.2.2:8090

/// true = ใช้ข้อมูลจำลอง ไม่ต้องมีเซิร์ฟเวอร์ (ค่าเริ่มต้น)
const useMock = bool.fromEnvironment('USE_MOCK', defaultValue: true);

/// ที่อยู่ของเซิร์ฟเวอร์ 10.0.2.2 คือที่อยู่ที่ emulator ใช้เรียกคอมพิวเตอร์ของเราเอง
const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8090');

/// เลขเวอร์ชันที่แสดงในแอป แก้พร้อมกับ version ใน pubspec.yaml
const appVersion = '1.0.0';
