import 'json_utils.dart';

/// สิทธิ์ของผู้ใช้ ชื่อตรงกับค่า role ของเซิร์ฟเวอร์
enum UserRole {
  caregiver('ผู้ดูแลผู้ป่วย'),
  admin('ผู้ดูแลระบบ');

  const UserRole(this.label);
  final String label;
}

/// ผู้ใช้หนึ่งคน
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.photoUrl = '',
    this.isVerified = true,
    this.isLineConnected = false,
    this.isTelegramConnected = false,
    this.notifyTelegram = false,
    this.patientCount = 0,
  });

  /// รับได้ทั้ง /api/user/profile และ /api/admin/users ซึ่งตั้งชื่อช่องไม่เหมือนกัน
  /// ใช้กับคำตอบของ /api/auth/login ไม่ได้ เพราะไม่มี id (ดู data/auth/auth_repository.dart)
  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int, // ไม่มี id ให้ error ทันที ดีกว่าได้ 0 แล้วจำผิดคน
    name: asText(json['name']),
    email: asText(json['email']),
    role: json['role'] == 'admin' ? UserRole.admin : UserRole.caregiver,
    phone: asText(json['phone']),
    photoUrl: asText(json['profileImage'] ?? json['profile']),
    // profile ไม่ส่งช่องนี้มา เพราะคนที่ล็อกอินได้คือคนที่ยืนยันอีเมลแล้ว
    isVerified: json['is_verified'] as bool? ?? true,
    isLineConnected: asBool(json['isLineConnected'] ?? json['is_linked_line']),
    isTelegramConnected: asBool(json['isTelegramConnected'] ?? json['is_telegram_connected']),
    notifyTelegram: asBool(json['notifyTelegram']),
  );

  /// ใช้จำคนที่ล็อกอินไว้ในเครื่อง ชื่อช่องเหมือน /api/user/profile จึงอ่านกลับด้วย fromJson ได้
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.name,
    'phone': phone,
    'profileImage': photoUrl,
    'isLineConnected': isLineConnected,
    'isTelegramConnected': isTelegramConnected,
    'notifyTelegram': notifyTelegram,
  };

  final int id;
  final String name;
  final String email;
  final UserRole role;
  final String phone;
  final String photoUrl;
  final bool isVerified;
  final bool isLineConnected;
  final bool isTelegramConnected;

  /// เปิดรับแจ้งเตือนทาง Telegram อยู่ไหม
  final bool notifyTelegram;

  /// ดูแลผู้ป่วยกี่คน ใช้ในหน้า A04 กับ A11
  final int patientCount;

  bool get isAdmin => role == UserRole.admin;

  /// สำเนาที่เปลี่ยนเฉพาะบางช่อง ช่องที่ไม่ใส่ใช้ค่าเดิม
  AppUser copyWith({String? name, String? email, UserRole? role, int? patientCount}) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    phone: phone,
    photoUrl: photoUrl,
    isVerified: isVerified,
    isLineConnected: isLineConnected,
    isTelegramConnected: isTelegramConnected,
    notifyTelegram: notifyTelegram,
    patientCount: patientCount ?? this.patientCount,
  );
}
