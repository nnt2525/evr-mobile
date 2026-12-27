import 'package:flutter/material.dart';

/// สีทั้งหมดของแอป มาจากภาพใน design/mockup
/// หน้าจอห้ามพิมพ์รหัสสีเอง ให้เรียกชื่อจากที่นี่ เวลาเปลี่ยนสีจะแก้ที่เดียว
abstract final class AppColors {
  // สีหลัก
  static const primary = Color(0xFF0B6BCB);
  static const primaryDark = Color(0xFF0A56A3); // ตัวหนังสือบนพื้นฟ้าอ่อน
  static const primarySoft = Color(0xFFE0EDFB); // พื้นฟ้าอ่อนหลังไอคอน
  static const selected = Color(0xFFF0F7FF); // พื้นของตัวเลือกที่เลือกอยู่

  // สีตามความหมาย
  static const emergency = Color(0xFFB91C1C); // เหตุฉุกเฉิน ปุ่มลบ
  static const emergencyDark = Color(0xFF971616); // กล่องบนพื้นแดงของหน้า C02
  static const success = Color(0xFF15803D); // สำเร็จ ปิดเหตุ
  static const danger = Color(0xFFDC2626); // จุดแดง และแท่งไมค์ซ้าย
  static const orange = Color(0xFFC2410C); // แท่งไมค์ขวา

  // พื้นและเส้น
  static const background = Color(0xFFF4F6FA);
  static const surface = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const fieldBorder = Color(0xFFCBD5E1);
  static const dangerBorder = Color(0xFFFCA5A5); // ขอบการ์ดที่มีปัญหา
  static const warningBorder = Color(0xFFFCD34D); // ขอบการ์ดที่ต้องทำต่อ

  // ตัวหนังสือ
  static const text = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);

  /// สีวงกลมของผู้ป่วย คนเดิมได้สีเดิมทุกหน้า
  static Color patientAvatar(int id) => _patientAvatars[(id - 1) % _patientAvatars.length];
  static const _patientAvatars = [
    Color(0xFF1D4ED8),
    Color(0xFF0E7490),
    Color(0xFF15803D),
    Color(0xFFC2410C),
    Color(0xFF7C3AED),
  ];

  /// สีวงกลมของผู้ใช้ ผู้ดูแลระบบเป็นสีเข้มเสมอ
  static Color userAvatar(int id, {bool isAdmin = false}) =>
      isAdmin ? text : _userAvatars[(id - 2) % _userAvatars.length];
  static const _userAvatars = [
    Color(0xFF0B6BCB),
    Color(0xFF7C3AED),
    Color(0xFF15803D),
    Color(0xFF64748B),
  ];
}

/// โทนสีของป้าย กล่องข้อความ และพื้นหลังไอคอน: พื้นอ่อนคู่กับตัวหนังสือเข้ม
/// ใช้เป็นคู่เสมอ จะได้อ่านออกทุกป้าย
enum Tone {
  red(Color(0xFFFEE2E2), Color(0xFF991B1B)),
  yellow(Color(0xFFFEF3C7), Color(0xFF92400E)),
  green(Color(0xFFDCFCE7), Color(0xFF166534)),
  blue(Color(0xFFE0F2FE), Color(0xFF075985)),
  purple(Color(0xFFEDE9FE), Color(0xFF5B21B6)),
  orange(Color(0xFFFFEDD5), Color(0xFF9A3412)),
  grey(Color(0xFFF1F5F9), Color(0xFF475569)),
  dark(Color(0xFF0F172A), Colors.white);

  const Tone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

/// ระยะห่างและมุมมนที่ใช้ซ้ำทั้งแอป
abstract final class AppSizes {
  static const page = 16.0; // ขอบซ้ายขวาของหน้า
  static const gap = 12.0; // ระหว่างการ์ด
  static const cardRadius = 14.0;
  static const controlRadius = 12.0; // ปุ่มและช่องกรอก
  static const tapTarget = 48.0; // ปุ่มและจุดกดต้องสูงอย่างน้อยเท่านี้
}

const _fontFamily = 'IBMPlexSansThai';

/// หน้าตาพื้นฐานของทุกหน้า ปุ่ม ช่องกรอก และแถบบน ได้สไตล์จากที่นี่โดยไม่ต้องตั้งซ้ำ
ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    error: AppColors.emergency,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.fieldBorder,
    outlineVariant: AppColors.border,
    surfaceTint: Colors.transparent, // ไม่ให้พื้นขาวกลายเป็นสีอมฟ้าตอนเลื่อน
  );

  // Flutter เว้นช่องไฟเพิ่มให้ภาษาอังกฤษ ภาษาไทยจะดูห่างเกินไป จึงตั้งเป็น 0 ทุกแบบ
  TextStyle style(double size, FontWeight weight, [Color? color]) =>
      TextStyle(fontSize: size, fontWeight: weight, color: color, letterSpacing: 0);

  // ชื่อสไตล์ตัวหนังสือที่หน้าจอเรียกใช้ เช่น Theme.of(context).textTheme.titleMedium
  final text = TextTheme(
    headlineMedium: style(26, FontWeight.w700), // หัวเรื่องของหน้าก่อนล็อกอิน
    headlineSmall: style(22, FontWeight.w700), // หัวเรื่องใหญ่ในหน้า
    titleLarge: style(18, FontWeight.w700), // ชื่อหน้าบนแถบบน
    titleMedium: style(16, FontWeight.w600), // หัวข้อและชื่อในการ์ด
    titleSmall: style(14, FontWeight.w600),
    bodyLarge: style(16, FontWeight.w400), // ข้อความในช่องกรอก
    bodyMedium: style(14, FontWeight.w400), // ข้อความทั่วไป
    bodySmall: style(13, FontWeight.w400, AppColors.textSecondary), // ข้อความรอง
    labelLarge: style(15, FontWeight.w600), // บนปุ่ม
    labelMedium: style(14, FontWeight.w500), // ชื่อช่องกรอก
    labelSmall: style(12, FontWeight.w600), // ในป้ายสถานะ
  );

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSizes.controlRadius),
  );
  const buttonSize = Size(64, AppSizes.tapTarget);

  OutlineInputBorder fieldBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.controlRadius),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    colorScheme: colors,
    fontFamily: _fontFamily,
    textTheme: text,
    scaffoldBackgroundColor: AppColors.background,
    dividerTheme: const DividerThemeData(color: AppColors.border, space: 1, thickness: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: AppColors.border)),
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(Icons.arrow_back_ios_new, size: 20),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: controlShape,
        textStyle: text.labelLarge?.copyWith(fontFamily: _fontFamily),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: controlShape,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.fieldBorder),
        textStyle: text.labelLarge?.copyWith(fontFamily: _fontFamily),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
        textStyle: text.titleSmall?.copyWith(fontFamily: _fontFamily),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      errorMaxLines: 3,
      border: fieldBorder(AppColors.fieldBorder),
      enabledBorder: fieldBorder(AppColors.fieldBorder),
      disabledBorder: fieldBorder(AppColors.border),
      focusedBorder: fieldBorder(AppColors.primary, 2),
      errorBorder: fieldBorder(AppColors.emergency),
      focusedErrorBorder: fieldBorder(AppColors.emergency, 2),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      showCheckmark: false,
      shape: const StadiumBorder(),
      side: const BorderSide(color: AppColors.fieldBorder),
      labelStyle: text.titleSmall?.copyWith(fontFamily: _fontFamily, color: AppColors.text),
      // ตอนถูกเลือก
      secondaryLabelStyle: text.titleSmall?.copyWith(fontFamily: _fontFamily, color: Colors.white),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      height: 64,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: _tabColor(states)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          color: _tabColor(states),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.cardRadius)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      showDragHandle: true,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

Color _tabColor(Set<WidgetState> states) =>
    states.contains(WidgetState.selected) ? AppColors.primary : AppColors.textSecondary;
