import '../data/repos.dart';
import '../utils/format.dart';

/// เจ้าของหน้า
enum PageOwner {
  nont('นนท์'),
  ang('อัง'),
  kit('กิต');

  const PageOwner(this.label);
  final String label;
}

/// ข้อมูลของหน้าหนึ่งหน้า ใช้แสดงในหน้าเปล่า หน้า /dev/pages และป้าย "ข้อมูลจำลอง"
class PageInfo {
  const PageInfo(
    this.code,
    this.title,
    this.owner,
    this.paths, {
    this.topics = const [],
    this.counted = true,
  });

  /// รหัสหน้า เช่น C06 ตรงกับชื่อไฟล์และภาพ mockup
  final String code;
  final String title;
  final PageOwner owner;

  /// ตัวอย่าง route ที่กดเปิดได้จริงด้วยข้อมูลจำลอง
  final List<String> paths;

  /// ข้อมูลเรื่องไหนบ้างที่หน้านี้ใช้ ถ้ามีเรื่องไหนยังเป็นข้อมูลจำลอง จะมีป้ายที่มุมจอ
  final List<Topic> topics;

  /// นับเป็นหน้าหลักของเจ้าของไหม (ช่อง "นับ" ใน docs/pages.md)
  final bool counted;
}

PageInfo pageInfo(String code) => allPages.firstWhere((page) => page.code == code);

/// ทุกหน้าในแอป ตรงกับตารางใน docs/pages.md
final allPages = <PageInfo>[
  PageInfo(
    'C01',
    'แดชบอร์ด',
    PageOwner.nont,
    ['/home'],
    topics: [Topic.alert, Topic.patient, Topic.device, Topic.inbox],
  ),
  PageInfo(
    'C02',
    'แจ้งเตือนฉุกเฉิน',
    PageOwner.nont,
    ['/alert/6/live'],
    topics: [Topic.alert, Topic.audio],
  ),
  PageInfo(
    'C03',
    'รายละเอียดเหตุ',
    PageOwner.nont,
    ['/alert/5'],
    topics: [Topic.alert, Topic.audio],
  ),
  PageInfo('C04', 'ปิดเหตุ', PageOwner.nont, ['/alert/5/close'], topics: [Topic.alert]),
  PageInfo(
    'C05',
    'กล่องการแจ้งเตือน',
    PageOwner.nont,
    ['/notifications', '/notifications?announcement=2'],
    topics: [Topic.inbox, Topic.announcement],
  ),
  PageInfo(
    'C06',
    'ผู้ป่วยในความดูแล',
    PageOwner.ang,
    ['/patients'],
    topics: [Topic.patient, Topic.alert],
  ),
  PageInfo(
    'C07',
    'ข้อมูลผู้ป่วย',
    PageOwner.ang,
    ['/patient/1'],
    topics: [Topic.patient, Topic.careNote, Topic.round, Topic.alert],
  ),
  PageInfo(
    'C08',
    'เพิ่ม/แก้ไขผู้ป่วย',
    PageOwner.ang,
    ['/patient/new', '/patient/1/edit'],
    topics: [Topic.patient, Topic.device],
  ),
  PageInfo(
    'C09',
    'บันทึกการดูแล',
    PageOwner.ang,
    ['/patient/1/notes'],
    topics: [Topic.careNote, Topic.patient],
  ),
  PageInfo(
    'C10',
    'เพิ่ม/แก้ไขบันทึก',
    PageOwner.ang,
    ['/patient/1/notes/new', '/patient/1/notes/3'],
    topics: [Topic.careNote, Topic.patient],
  ),
  PageInfo('C11', 'ประวัติเหตุการณ์', PageOwner.nont, ['/history'], topics: [Topic.alert]),
  PageInfo(
    'C12',
    'ประวัติ: แท็บปฏิทิน',
    PageOwner.nont,
    ['/history?tab=calendar'],
    topics: [Topic.alert],
    counted: false,
  ),
  PageInfo(
    'C13',
    'ประวัติ: แท็บสถิติ',
    PageOwner.nont,
    ['/history?tab=stats'],
    topics: [Topic.alert],
    counted: false,
  ),
  PageInfo(
    'C14',
    'เหตุการณ์รายวัน',
    PageOwner.nont,
    ['/history/day/${dateKey(DateTime.now())}'],
    topics: [Topic.alert],
  ),
  PageInfo('C15', 'รอบตรวจเยี่ยม', PageOwner.nont, ['/rounds'], topics: [Topic.round]),
  PageInfo(
    'C16',
    'ตั้งรอบตรวจเยี่ยม',
    PageOwner.nont,
    ['/rounds/new', '/rounds/1'],
    topics: [Topic.round, Topic.patient],
  ),
  PageInfo(
    'C17',
    'ตั้งค่าการแจ้งเตือน',
    PageOwner.nont,
    ['/settings/notifications'],
    topics: [Topic.user],
  ),
  PageInfo('C18', 'ข้อมูลส่วนตัว', PageOwner.ang, ['/account'], topics: [Topic.user]),
  PageInfo('C19', 'ข้อมูลในเครื่อง', PageOwner.ang, ['/local-data'], topics: [Topic.localData]),
  PageInfo('C20', 'ช่วยเหลือ', PageOwner.kit, ['/help'], counted: false),
  PageInfo('A01', 'ภาพรวมระบบ', PageOwner.kit, ['/admin'], topics: [Topic.admin]),
  PageInfo('A02', 'จัดการผู้ป่วย', PageOwner.ang, ['/admin/patients'], topics: [Topic.patient]),
  PageInfo(
    'A03',
    'แก้ไขข้อมูลผู้ป่วย (ผู้ดูแลระบบ)',
    PageOwner.ang,
    ['/admin/patient/6/edit'],
    topics: [Topic.patient],
    counted: false,
  ),
  PageInfo(
    'A04',
    'มอบหมายผู้ดูแล',
    PageOwner.ang,
    ['/admin/patient/6/caregivers'],
    topics: [Topic.patient, Topic.user],
  ),
  PageInfo('A05', 'อุปกรณ์ทั้งหมด', PageOwner.kit, ['/admin/devices'], topics: [Topic.device]),
  PageInfo('A06', 'ลงทะเบียนอุปกรณ์', PageOwner.kit, ['/admin/device/new'], topics: [Topic.device]),
  PageInfo(
    'A07',
    'รายละเอียดอุปกรณ์',
    PageOwner.kit,
    ['/admin/device/3'],
    topics: [Topic.device, Topic.alert],
  ),
  PageInfo('A08', 'ไฟล์เสียงเหตุการณ์', PageOwner.ang, ['/admin/audio'], topics: [Topic.audio]),
  PageInfo(
    'A09',
    'ประกาศถึงผู้ดูแล',
    PageOwner.kit,
    ['/admin/announcements'],
    topics: [Topic.announcement],
  ),
  PageInfo(
    'A10',
    'สร้าง/แก้ไขประกาศ',
    PageOwner.kit,
    ['/admin/announcement/new', '/admin/announcement/2'],
    topics: [Topic.announcement, Topic.user],
  ),
  PageInfo('A11', 'บัญชีผู้ใช้งาน', PageOwner.kit, ['/admin/users'], topics: [Topic.user]),
  PageInfo('A12', 'แก้ไขสิทธิ์ผู้ใช้', PageOwner.kit, ['/admin/user/3'], topics: [Topic.user]),
  PageInfo(
    'A13',
    'รายงานเวลารับทราบ',
    PageOwner.kit,
    ['/admin/reports'],
    topics: [Topic.admin, Topic.device],
  ),
  PageInfo(
    'A14',
    'บัญชีของฉัน (ผู้ดูแลระบบ)',
    PageOwner.kit,
    ['/admin/account'],
    topics: [Topic.user],
  ),
  PageInfo('G01', 'เข้าสู่ระบบ', PageOwner.nont, ['/login'], topics: [Topic.auth], counted: false),
  PageInfo(
    'G02',
    'สมัครสมาชิก',
    PageOwner.ang,
    ['/register'],
    topics: [Topic.auth],
    counted: false,
  ),
  PageInfo(
    'G03',
    'ยืนยันอีเมล',
    PageOwner.ang,
    ['/verify-email'],
    topics: [Topic.auth],
    counted: false,
  ),
  PageInfo('G04', 'ลืมรหัสผ่าน', PageOwner.kit, ['/forgot'], topics: [Topic.auth], counted: false),
  PageInfo(
    'G05',
    'ตั้งรหัสผ่านใหม่',
    PageOwner.kit,
    ['/reset'],
    topics: [Topic.auth],
    counted: false,
  ),
  PageInfo(
    'X01',
    'เปลี่ยนรหัสผ่าน',
    PageOwner.kit,
    ['/account/password'],
    topics: [Topic.user],
    counted: false,
  ),
  PageInfo(
    'X02',
    'ลบบัญชี',
    PageOwner.ang,
    ['/account/delete'],
    topics: [Topic.user],
    counted: false,
  ),
];
