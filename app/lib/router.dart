import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/account/c17_notification_settings_page.dart';
import 'pages/account/c18_profile_page.dart';
import 'pages/account/c19_local_data_page.dart';
import 'pages/account/c20_help_page.dart';
import 'pages/account/x01_change_password_page.dart';
import 'pages/account/x02_delete_account_page.dart';
import 'pages/admin/a01_admin_home_page.dart';
import 'pages/admin/a02_admin_patients_page.dart';
import 'pages/admin/a03_admin_patient_edit_page.dart';
import 'pages/admin/a04_assign_caregivers_page.dart';
import 'pages/admin/a05_devices_page.dart';
import 'pages/admin/a06_device_register_page.dart';
import 'pages/admin/a07_device_detail_page.dart';
import 'pages/admin/a08_audio_files_page.dart';
import 'pages/admin/a09_announcements_page.dart';
import 'pages/admin/a10_announcement_form_page.dart';
import 'pages/admin/a11_users_page.dart';
import 'pages/admin/a12_user_edit_page.dart';
import 'pages/admin/a13_response_report_page.dart';
import 'pages/admin/a14_admin_account_page.dart';
import 'pages/alerts/c01_dashboard_page.dart';
import 'pages/alerts/c02_alert_live_page.dart';
import 'pages/alerts/c03_alert_detail_page.dart';
import 'pages/alerts/c04_alert_close_page.dart';
import 'pages/alerts/c05_notifications_page.dart';
import 'pages/auth/g01_login_page.dart';
import 'pages/auth/g02_register_page.dart';
import 'pages/auth/g03_verify_email_page.dart';
import 'pages/auth/g04_forgot_password_page.dart';
import 'pages/auth/g05_reset_password_page.dart';
import 'pages/dev_pages_page.dart';
import 'pages/history/c11_history_page.dart';
import 'pages/history/c14_day_events_page.dart';
import 'pages/page_info.dart';
import 'pages/patients/c06_patients_page.dart';
import 'pages/patients/c07_patient_detail_page.dart';
import 'pages/patients/c08_patient_form_page.dart';
import 'pages/patients/c09_care_notes_page.dart';
import 'pages/patients/c10_care_note_form_page.dart';
import 'pages/rounds/c15_rounds_page.dart';
import 'pages/rounds/c16_round_form_page.dart';
import 'pages/splash_page.dart';
import 'state/auth_state.dart';
import 'state/page_access.dart';
import 'widgets/app_shell.dart';
import 'widgets/mock_banner.dart';
import 'widgets/state_views.dart';

/// เส้นทางทั้งหมดของแอป: route ไหนเปิดหน้าไหน ตรงกับตารางใน docs/pages.md
GoRouter createRouter(AuthState auth) => GoRouter(
  refreshListenable: auth, // ล็อกอินหรือออกจากระบบเมื่อไร จะเรียก redirect ตรวจใหม่
  redirect: (context, state) {
    final path = state.uri.path;
    if (!auth.isReady) return path == '/' ? null : '/'; // รอที่หน้าโลโก้ก่อน
    final user = auth.isLoggedIn ? auth.user : null;
    return canOpen(user, path) ? null : homePathOf(user); // null = เปิดหน้าที่ขอได้เลย
  },
  errorBuilder: (context, state) => const _NotFoundPage(),
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashPage()),

    // ก่อนล็อกอิน
    _page('G01', '/login', (state) => const LoginPage()),
    _page('G02', '/register', (state) => const RegisterPage()),
    _page('G03', '/verify-email', (state) => VerifyEmailPage(email: state.extra as String?)),
    _page('G04', '/forgot', (state) => const ForgotPasswordPage()),
    _page('G05', '/reset', (state) => ResetPasswordPage(email: state.extra as String?)),

    // แท็บของผู้ดูแล
    _tabs(
      const [
        AppTab('หน้าหลัก', Icons.home_outlined),
        AppTab('ผู้ป่วย', Icons.people_outline),
        AppTab('แจ้งเตือน', Icons.notifications_none),
        AppTab('ประวัติ', Icons.history),
        AppTab('บัญชี', Icons.person_outline),
      ],
      [
        _page('C01', '/home', (state) => const DashboardPage()),
        _page('C06', '/patients', (state) => const PatientsPage()),
        _page('C05', '/notifications', (state) {
          final id = int.tryParse(state.uri.queryParameters['announcement'] ?? '');
          return NotificationsPage(key: ValueKey(id), announcementId: id);
        }),
        _page('C11', '/history', (state) {
          final tab = HistoryTab.values.asNameMap()[state.uri.queryParameters['tab']];
          // key เปลี่ยนเมื่อ ?tab= เปลี่ยน หน้าจึงเปิดแท็บใหม่ให้ถูก
          return HistoryPage(key: ValueKey(tab), initialTab: tab ?? HistoryTab.list);
        }),
        _page('C18', '/account', (state) => const ProfilePage()),
      ],
    ),

    // แท็บของผู้ดูแลระบบ
    _tabs(
      const [
        AppTab('ภาพรวม', Icons.dashboard_outlined),
        AppTab('ผู้ป่วย', Icons.people_outline),
        AppTab('อุปกรณ์', Icons.mic_none),
        AppTab('ผู้ใช้', Icons.verified_user_outlined),
        AppTab('บัญชี', Icons.person_outline),
      ],
      [
        _page('A01', '/admin', (state) => const AdminHomePage()),
        _page('A02', '/admin/patients', (state) => const AdminPatientsPage()),
        _page('A05', '/admin/devices', (state) => const DevicesPage()),
        _page('A11', '/admin/users', (state) => const UsersPage()),
        _page('A14', '/admin/account', (state) => const AdminAccountPage()),
      ],
    ),

    // ด้านล่างเป็นหน้าเต็มจอ เปิดทับหน้าเดิมด้วย context.push
    // หน้าที่ลงท้าย /new ต้องอยู่ก่อน /:id ไม่งั้นคำว่า new จะถูกอ่านเป็นเลข id

    // เหตุฉุกเฉินและประวัติ
    _page('C02', '/alert/:id/live', (state) => AlertLivePage(alertId: _id(state))),
    _page('C04', '/alert/:id/close', (state) => AlertClosePage(alertId: _id(state))),
    _page('C03', '/alert/:id', (state) => AlertDetailPage(alertId: _id(state))),
    _page('C14', '/history/day/:date', (state) {
      final date = DateTime.tryParse(state.pathParameters['date']!);
      return DayEventsPage(date: date ?? DateTime.now());
    }),

    // ผู้ป่วยและบันทึกการดูแล
    _page('C08', '/patient/new', (state) => const PatientFormPage()),
    _page('C07', '/patient/:id', (state) => PatientDetailPage(patientId: _id(state))),
    _page('C08', '/patient/:id/edit', (state) => PatientFormPage(patientId: _id(state))),
    _page('C09', '/patient/:id/notes', (state) => CareNotesPage(patientId: _id(state))),
    _page('C10', '/patient/:id/notes/new', (state) => CareNoteFormPage(patientId: _id(state))),
    _page(
      'C10',
      '/patient/:id/notes/:noteId',
      (state) => CareNoteFormPage(patientId: _id(state), noteId: _id(state, 'noteId')),
    ),

    // รอบตรวจเยี่ยม
    _page('C15', '/rounds', (state) => const RoundsPage()),
    _page('C16', '/rounds/new', (state) => const RoundFormPage()),
    _page('C16', '/rounds/:id', (state) => RoundFormPage(roundId: _id(state))),

    // บัญชีและตั้งค่า
    _page('C17', '/settings/notifications', (state) => const NotificationSettingsPage()),
    _page('C19', '/local-data', (state) => const LocalDataPage()),
    _page('C20', '/help', (state) => const HelpPage()),
    _page('X01', '/account/password', (state) => const ChangePasswordPage()),
    _page('X02', '/account/delete', (state) => const DeleteAccountPage()),

    // ผู้ดูแลระบบ
    _page('A03', '/admin/patient/:id/edit', (state) => AdminPatientEditPage(patientId: _id(state))),
    _page(
      'A04',
      '/admin/patient/:id/caregivers',
      (state) => AssignCaregiversPage(patientId: _id(state)),
    ),
    _page('A06', '/admin/device/new', (state) => const DeviceRegisterPage()),
    _page('A07', '/admin/device/:id', (state) => DeviceDetailPage(deviceId: _id(state))),
    _page('A08', '/admin/audio', (state) => const AudioFilesPage()),
    _page('A09', '/admin/announcements', (state) => const AnnouncementsPage()),
    _page('A10', '/admin/announcement/new', (state) => const AnnouncementFormPage()),
    _page(
      'A10',
      '/admin/announcement/:id',
      (state) => AnnouncementFormPage(announcementId: _id(state)),
    ),
    _page('A12', '/admin/user/:id', (state) => UserEditPage(userId: _id(state))),
    _page('A13', '/admin/reports', (state) => const ResponseReportPage()),

    // รวมลิงก์ทุกหน้า มีเฉพาะตอนรันแบบ debug แอปที่ส่งให้คนอื่นใช้จะไม่มี
    if (kDebugMode) GoRoute(path: '/dev/pages', builder: (context, state) => const DevPagesPage()),
  ],
);

/// หนึ่ง route เปิดหนึ่งหน้า ครอบด้วยป้าย "ข้อมูลจำลอง" ตามเรื่องที่หน้านั้นใช้
GoRoute _page(String code, String path, Widget Function(GoRouterState state) build) => GoRoute(
  path: path,
  builder: (context, state) => MockBanner(topics: pageInfo(code).topics, child: build(state)),
);

/// กลุ่มหน้าที่มีแถบเมนูล่าง tabs กับ pages เรียงคู่กัน
/// แต่ละแท็บจำหน้าของตัวเองไว้ สลับกลับมาแล้วอยู่ที่เดิม
StatefulShellRoute _tabs(List<AppTab> tabs, List<GoRoute> pages) => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => AppShell(shell: shell, tabs: tabs),
  branches: [
    for (final page in pages) StatefulShellBranch(routes: [page]),
  ],
);

/// อ่านเลขจาก route เช่น /patient/1 ได้ 1
/// ถ้าไม่ใช่ตัวเลขได้ 0 ซึ่งไม่มีใครใช้ หน้านั้นจะแสดงว่าไม่พบข้อมูล
int _id(GoRouterState state, [String name = 'id']) =>
    int.tryParse(state.pathParameters[name]!) ?? 0;

/// route ที่ไม่มีในแอป เช่น ลิงก์เก่าในแจ้งเตือน
class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: EmptyView(
        icon: Icons.search_off,
        message: 'ไม่พบหน้านี้',
        action: OutlinedButton(onPressed: () => context.go('/'), child: const Text('กลับหน้าหลัก')),
      ),
    ),
  );
}
