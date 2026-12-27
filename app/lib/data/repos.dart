import 'admin/admin_mock.dart';
import 'admin/admin_repository.dart';
import 'alert/alert_mock.dart';
import 'alert/alert_repository.dart';
import 'announcement/announcement_mock.dart';
import 'announcement/announcement_repository.dart';
import 'audio/audio_mock.dart';
import 'audio/audio_repository.dart';
import 'auth/auth_mock.dart';
import 'auth/auth_repository.dart';
import 'care_note/care_note_mock.dart';
import 'care_note/care_note_repository.dart';
import 'device/device_mock.dart';
import 'device/device_repository.dart';
import 'inbox/inbox_mock.dart';
import 'inbox/inbox_repository.dart';
import 'local/local_data_mock.dart';
import 'local/local_data_repository.dart';
import 'mock_store.dart';
import 'patient/patient_mock.dart';
import 'patient/patient_repository.dart';
import 'round/round_mock.dart';
import 'round/round_repository.dart';
import 'user/user_mock.dart';
import 'user/user_repository.dart';

/// เรื่องของข้อมูล ใช้บอกว่าหน้าไหนใช้ข้อมูลเรื่องอะไร (ดู pages/page_info.dart)
enum Topic {
  auth,
  alert,
  patient,
  careNote,
  audio,
  device,
  user,
  announcement,
  round,
  inbox,
  admin,
  localData,
}

/// จุดเดียวที่เลือกว่าแต่ละเรื่องใช้ข้อมูลจำลองหรือของจริง หน้าจอเรียกผ่านที่นี่เสมอ เช่น
///   final patients = await Repos.patient.list();
///
/// ต่อของจริงแล้ว (/evr-api หรือ /evr-local) ให้แก้บรรทัดของเรื่องนั้น เช่น
///   static PatientRepository patient = useMock ? PatientMock() : PatientApi(ApiClient.instance);
/// หน้าจอไม่ต้องแก้ เพราะทั้งสองตัวทำตามรายการคำสั่งเดียวกัน เรื่องที่ยังไม่แก้จะใช้ข้อมูลจำลองต่อไป
///
/// เซิร์ฟเวอร์ยังมีไม่ครบทุกคำสั่ง ให้เริ่มจาก `class UserApi extends UserMock`
/// แล้วเขียนทับเฉพาะคำสั่งที่มีแล้ว ป้าย "ข้อมูลจำลอง" จะยังอยู่จนกว่าจะเปลี่ยนเป็น implements
abstract final class Repos {
  static AuthRepository auth = AuthMock();
  static AlertRepository alert = AlertMock();
  static PatientRepository patient = PatientMock();
  static CareNoteRepository careNote = CareNoteMock();
  static AudioRepository audio = AudioMock();
  static DeviceRepository device = DeviceMock();
  static UserRepository user = UserMock();
  static AnnouncementRepository announcement = AnnouncementMock();
  static RoundRepository round = RoundMock();
  static InboxRepository inbox = InboxMock();
  static AdminRepository admin = AdminMock();
  static LocalDataRepository localData = LocalDataMock();

  /// เรื่องนี้ยังใช้ข้อมูลจำลองอยู่ไหม ถ้าใช่ หน้านั้นจะมีป้าย "ข้อมูลจำลอง" ที่มุมจอ
  static bool isMock(Topic topic) {
    final Object repository = switch (topic) {
      Topic.auth => auth,
      Topic.alert => alert,
      Topic.patient => patient,
      Topic.careNote => careNote,
      Topic.audio => audio,
      Topic.device => device,
      Topic.user => user,
      Topic.announcement => announcement,
      Topic.round => round,
      Topic.inbox => inbox,
      Topic.admin => admin,
      Topic.localData => localData,
    };
    return repository is MockData;
  }
}
