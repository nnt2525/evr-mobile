# รายการหน้าทั้งหมด

ไฟล์อยู่ใต้ `app/lib/pages/` ภาพของแต่ละหน้าอยู่ใน `design/mockup/` ชื่อไฟล์ขึ้นต้นด้วยรหัสเดียวกัน รายละเอียดว่าหน้านั้นต้องมีอะไรอยู่ในคู่มือของเจ้าของ: [นนท์](people/nont.md) · [อัง](people/ang.md) · [กิต](people/kit.md)

คำที่ต้องรู้: **route** คือที่อยู่ของหน้าในแอป เหมือน URL ของเว็บ `:id` แปลว่าใส่เลขจริงลงไป เช่น `/patient/1`

| | นนท์ | อัง | กิต |
|---|---|---|---|
| หน้าหลักที่นับ | 10 | 10 | 10 |
| หน้าเสริม | 3 | 4 | 4 |

ช่อง "นับ" คือหน้าที่ใช้นับจำนวนหน้าต่อคน หน้าเสริมไม่นับไว้ก่อนเพราะวิชาไม่นับ Login / Register / Forgot และแท็บของหน้าเดียวกัน หน้า A03 กับ C20 เป็นหน้าเต็มที่มี route เอง ใช้เป็นหน้าสำรองได้

| รหัส | หน้า | คนทำ | นับ | route | ไฟล์ | class |
|---|---|---|---|---|---|---|
| C01 | แดชบอร์ด | นนท์ | ✓ | `/home` | `alerts/c01_dashboard_page.dart` | `DashboardPage` |
| C02 | แจ้งเตือนฉุกเฉิน | นนท์ | ✓ | `/alert/:id/live` | `alerts/c02_alert_live_page.dart` | `AlertLivePage` |
| C03 | รายละเอียดเหตุ | นนท์ | ✓ | `/alert/:id` | `alerts/c03_alert_detail_page.dart` | `AlertDetailPage` |
| C04 | ปิดเหตุ | นนท์ | ✓ | `/alert/:id/close` | `alerts/c04_alert_close_page.dart` | `AlertClosePage` |
| C05 | กล่องการแจ้งเตือน | นนท์ | ✓ | `/notifications` | `alerts/c05_notifications_page.dart` | `NotificationsPage` |
| C06 | ผู้ป่วยในความดูแล | อัง | ✓ | `/patients` | `patients/c06_patients_page.dart` | `PatientsPage` |
| C07 | ข้อมูลผู้ป่วย | อัง | ✓ | `/patient/:id` | `patients/c07_patient_detail_page.dart` | `PatientDetailPage` |
| C08 | เพิ่ม/แก้ไขผู้ป่วย | อัง | ✓ | `/patient/new`<br>`/patient/:id/edit` | `patients/c08_patient_form_page.dart` | `PatientFormPage` |
| C09 | บันทึกการดูแล | อัง | ✓ | `/patient/:id/notes` | `patients/c09_care_notes_page.dart` | `CareNotesPage` |
| C10 | เพิ่ม/แก้ไขบันทึก | อัง | ✓ | `/patient/:id/notes/new`<br>`/patient/:id/notes/:noteId` | `patients/c10_care_note_form_page.dart` | `CareNoteFormPage` |
| C11 | ประวัติเหตุการณ์ | นนท์ | ✓ | `/history` | `history/c11_history_page.dart` | `HistoryPage` |
| C12 | ประวัติ: แท็บปฏิทิน | นนท์ |  | `/history?tab=calendar` | `history/c12_history_calendar_tab.dart` | `HistoryCalendarTab` |
| C13 | ประวัติ: แท็บสถิติ | นนท์ |  | `/history?tab=stats` | `history/c13_history_stats_tab.dart` | `HistoryStatsTab` |
| C14 | เหตุการณ์รายวัน | นนท์ | ✓ | `/history/day/:date` | `history/c14_day_events_page.dart` | `DayEventsPage` |
| C15 | รอบตรวจเยี่ยม | นนท์ | ✓ | `/rounds` | `rounds/c15_rounds_page.dart` | `RoundsPage` |
| C16 | ตั้งรอบตรวจเยี่ยม | นนท์ | ✓ | `/rounds/new`<br>`/rounds/:id` | `rounds/c16_round_form_page.dart` | `RoundFormPage` |
| C17 | ตั้งค่าการแจ้งเตือน | นนท์ | ✓ | `/settings/notifications` | `account/c17_notification_settings_page.dart` | `NotificationSettingsPage` |
| C18 | ข้อมูลส่วนตัว | อัง | ✓ | `/account` | `account/c18_profile_page.dart` | `ProfilePage` |
| C19 | ข้อมูลในเครื่อง | อัง | ✓ | `/local-data` | `account/c19_local_data_page.dart` | `LocalDataPage` |
| C20 | ช่วยเหลือ | กิต |  | `/help` | `account/c20_help_page.dart` | `HelpPage` |
| A01 | ภาพรวมระบบ | กิต | ✓ | `/admin` | `admin/a01_admin_home_page.dart` | `AdminHomePage` |
| A02 | จัดการผู้ป่วย | อัง | ✓ | `/admin/patients` | `admin/a02_admin_patients_page.dart` | `AdminPatientsPage` |
| A03 | แก้ไขข้อมูลผู้ป่วย (ผู้ดูแลระบบ) | อัง |  | `/admin/patient/:id/edit` | `admin/a03_admin_patient_edit_page.dart` | `AdminPatientEditPage` |
| A04 | มอบหมายผู้ดูแล | อัง | ✓ | `/admin/patient/:id/caregivers` | `admin/a04_assign_caregivers_page.dart` | `AssignCaregiversPage` |
| A05 | อุปกรณ์ทั้งหมด | กิต | ✓ | `/admin/devices` | `admin/a05_devices_page.dart` | `DevicesPage` |
| A06 | ลงทะเบียนอุปกรณ์ | กิต | ✓ | `/admin/device/new` | `admin/a06_device_register_page.dart` | `DeviceRegisterPage` |
| A07 | รายละเอียดอุปกรณ์ | กิต | ✓ | `/admin/device/:id` | `admin/a07_device_detail_page.dart` | `DeviceDetailPage` |
| A08 | ไฟล์เสียงเหตุการณ์ | อัง | ✓ | `/admin/audio` | `admin/a08_audio_files_page.dart` | `AudioFilesPage` |
| A09 | ประกาศถึงผู้ดูแล | กิต | ✓ | `/admin/announcements` | `admin/a09_announcements_page.dart` | `AnnouncementsPage` |
| A10 | สร้าง/แก้ไขประกาศ | กิต | ✓ | `/admin/announcement/new`<br>`/admin/announcement/:id` | `admin/a10_announcement_form_page.dart` | `AnnouncementFormPage` |
| A11 | บัญชีผู้ใช้งาน | กิต | ✓ | `/admin/users` | `admin/a11_users_page.dart` | `UsersPage` |
| A12 | แก้ไขสิทธิ์ผู้ใช้ | กิต | ✓ | `/admin/user/:id` | `admin/a12_user_edit_page.dart` | `UserEditPage` |
| A13 | รายงานเวลารับทราบ | กิต | ✓ | `/admin/reports` | `admin/a13_response_report_page.dart` | `ResponseReportPage` |
| A14 | บัญชีของฉัน (ผู้ดูแลระบบ) | กิต | ✓ | `/admin/account` | `admin/a14_admin_account_page.dart` | `AdminAccountPage` |
| G01 | เข้าสู่ระบบ | นนท์ |  | `/login` | `auth/g01_login_page.dart` | `LoginPage` |
| G02 | สมัครสมาชิก | อัง |  | `/register` | `auth/g02_register_page.dart` | `RegisterPage` |
| G03 | ยืนยันอีเมล | อัง |  | `/verify-email` | `auth/g03_verify_email_page.dart` | `VerifyEmailPage` |
| G04 | ลืมรหัสผ่าน | กิต |  | `/forgot` | `auth/g04_forgot_password_page.dart` | `ForgotPasswordPage` |
| G05 | ตั้งรหัสผ่านใหม่ | กิต |  | `/reset` | `auth/g05_reset_password_page.dart` | `ResetPasswordPage` |
| X01 | เปลี่ยนรหัสผ่าน | กิต |  | `/account/password` | `account/x01_change_password_page.dart` | `ChangePasswordPage` |
| X02 | ลบบัญชี | อัง |  | `/account/delete` | `account/x02_delete_account_page.dart` | `DeleteAccountPage` |

## จุดที่แอปตั้งใจให้ต่างจาก mockup

| จุด | ใน mockup | ในแอป | เพราะ |
|---|---|---|---|
| แถบเมนูล่าง | มีทุกหน้า | มีเฉพาะหน้าแท็บหลัก | หน้าลูกเปิดทับเต็มจอ ปุ่ม Back จึงกลับหน้าเดิมได้จากทุกทาง แบบเดียวกับแอปตัวอย่างของอาจารย์ |
| C02 C03 C04 C05 C11 C14 A08 | ตรวจพบคำว่า "ช่วยด้วย" | "ขอความช่วยเหลือ" กับเปอร์เซ็นต์ | โมเดลบอกได้แค่ใช่หรือไม่ใช่เสียงขอความช่วยเหลือ ไม่รู้คำพูด |
| ไฟล์เสียง | 0:08 | ตามไฟล์จริง (2 วินาที) | ระบบตัดเสียงทีละ 2 วินาที |
| C08 | ไม่มีเบอร์ญาติ | เพิ่มชื่อและเบอร์ญาติ | ปุ่มโทรหาญาติใน C02 ต้องใช้ |
| A07 | กราฟ 24 ชั่วโมง และปุ่มทดสอบ | 10 เหตุล่าสุด ไม่มีปุ่มทดสอบ | ระบบเก็บระดับไมค์เฉพาะตอนเกิดเหตุ และบอร์ดยังไม่มีคำสั่งทดสอบ |
| A13 | เวลาออนไลน์เฉลี่ยของบอร์ด | จำนวนออนไลน์และออฟไลน์ตอนนี้ | ระบบไม่ได้เก็บประวัติการเชื่อมต่อ |
| G04 G05 | ลิงก์ 30 นาที | รหัส 6 หลักทางอีเมล | ลิงก์เดิมเปิดหน้าเว็บโปรเจกต์ 1 ไม่ได้เปิดแอป |
| A14 | ไม่มีเมนูลบบัญชี | เพิ่มเมนูที่เปิดหน้า X02 | ผู้ใช้ทุกสิทธิ์ต้องลบบัญชีตัวเองได้ เพราะ Google Play บังคับ |
