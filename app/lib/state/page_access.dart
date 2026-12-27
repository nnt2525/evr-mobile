import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

// กติกาว่าใครเปิดหน้าไหนได้ router.dart ตรวจที่นี่ก่อนเปิดทุกหน้า
// user ที่เป็น null แปลว่ายังไม่ล็อกอิน

/// หน้า G01–G05 เปิดได้ก่อนล็อกอิน ล็อกอินแล้วไม่ต้องเห็นอีก
const publicPaths = {'/login', '/register', '/verify-email', '/forgot', '/reset'};

/// แท็บล่างของผู้ดูแล และของผู้ดูแลระบบ
const caregiverTabs = {'/home', '/patients', '/notifications', '/history', '/account'};
const adminTabs = {'/admin', '/admin/patients', '/admin/devices', '/admin/users', '/admin/account'};

/// หน้าแรกของแต่ละคน
String homePathOf(AppUser? user) {
  if (user == null) return '/login';
  return user.isAdmin ? '/admin' : '/home';
}

/// คนนี้เปิดหน้านี้ได้ไหม
bool canOpen(AppUser? user, String path) {
  if (path.startsWith('/dev/')) return kDebugMode; // หน้ารวมลิงก์ มีเฉพาะตอนรันแบบ debug
  if (user == null) return publicPaths.contains(path);
  if (path == '/' || publicPaths.contains(path)) return false;

  final isAdminPage = path == '/admin' || path.startsWith('/admin/');
  if (!user.isAdmin) return !isAdminPage;
  // ผู้ดูแลระบบมีแท็บของตัวเอง จึงไม่เข้าแท็บของผู้ดูแล แต่เปิดหน้าที่ใช้ร่วมกันได้ เช่น เปลี่ยนรหัสผ่าน
  return isAdminPage || !caregiverTabs.contains(path);
}

/// เป็นหน้าแท็บไหม แท็บเปิดด้วย go ส่วนหน้าอื่นเปิดด้วย push เพื่อให้กด Back กลับมาได้
bool isTab(String route) {
  final path = Uri.parse(route).path; // ตัด ?tab=... ออก
  return caregiverTabs.contains(path) || adminTabs.contains(path);
}
