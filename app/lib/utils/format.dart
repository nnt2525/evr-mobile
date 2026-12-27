import 'package:flutter/material.dart' show TimeOfDay;

// แปลงข้อมูลเป็นข้อความที่คนอ่าน: วันที่แบบ พ.ศ. เวลา ระดับเสียง ขนาดไฟล์
// วันที่ในระบบเก็บเป็น ค.ศ. เสมอ แปลงเป็น พ.ศ. เฉพาะตอนแสดงบนจอ

const _shortMonths = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', //
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

const _longMonths = [
  'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน', //
  'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม',
];

// วันจันทร์เป็นเลข 1 ถึงวันอาทิตย์เป็นเลข 7 ตามที่ DateTime.weekday กำหนด
const _shortWeekdays = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];

String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// 16 พ.ย. 2569 · ถ้า withYear เป็น false ได้ 16 พ.ย.
String thaiDate(DateTime date, {bool withYear = true}) {
  final text = '${date.day} ${_shortMonths[date.month - 1]}';
  return withYear ? '$text ${date.year + 543}' : text;
}

/// พ.ย. (ชื่อเดือนแบบย่อ)
String thaiMonthShort(DateTime date) => _shortMonths[date.month - 1];

/// พฤศจิกายน 2569
String thaiMonthYear(DateTime date) => '${_longMonths[date.month - 1]} ${date.year + 543}';

/// 16/11/2569 ใช้ในช่องกรอกวันที่
String thaiDateSlash(DateTime date) =>
    '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year + 543}';

/// จ อ พ พฤ ศ ส อา
String thaiWeekdayShort(DateTime date) => _shortWeekdays[date.weekday - 1];

/// 14:27
String timeText(DateTime date) => '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

/// 14:27:05
String timeWithSeconds(DateTime date) => '${timeText(date)}:${_twoDigits(date.second)}';

/// TimeOfDay (เวลาที่ไม่มีวันที่) เป็นข้อความ 08:00 ใช้เก็บลงตารางและแสดงบนจอ
String clockTime(TimeOfDay time) => '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

/// ข้อความ 08:00 กลับเป็น TimeOfDay
TimeOfDay parseClockTime(String text) {
  final [hour, minute] = text.split(':').map(int.parse).toList();
  return TimeOfDay(hour: hour, minute: minute);
}

/// เป็นวันเดียวกันไหม (ไม่สนเวลา)
bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// วันนี้ · เมื่อวาน · 16 พ.ย. 2569 · ถ้า withYear เป็น false ได้ 16 พ.ย.
String dayLabel(DateTime date, {bool withYear = true, DateTime? now}) {
  final today = now ?? DateTime.now();
  if (isSameDay(date, today)) return 'วันนี้';
  if (isSameDay(date, DateTime(today.year, today.month, today.day - 1))) return 'เมื่อวาน';
  return thaiDate(date, withYear: withYear);
}

/// วันนี้ 14:35 · 14 พ.ย. 22:05
String dayTimeLabel(DateTime date, {DateTime? now}) =>
    '${dayLabel(date, withYear: false, now: now)} ${timeText(date)}';

/// 2026-11-16 (ค.ศ.) ใช้ใน route /history/day/:date และตอนส่งวันที่ให้ API
String dateKey(DateTime date) => '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';

/// ระดับไมค์จากเซิร์ฟเวอร์เป็นเลข 0–1 แปลงเป็นเดซิเบลด้วยสูตรใน docs/api.md
double micToDb(double level) => level * 60 - 60;

/// -12 dB
String dbText(double level) => '${micToDb(level).round()} dB';

/// 0.94 → 94%
String percentText(double value) => '${(value * 100).round()}%';

/// 78 วินาที → 1.3 (ตัวเลขอย่างเดียว ใช้กับ StatCard ที่แสดงหน่วยแยก)
String minutesNumber(Duration duration) => (duration.inSeconds / 60).toStringAsFixed(1);

/// 78 วินาที → 1.3 นาที
String minutesText(Duration duration) => '${minutesNumber(duration)} นาที';

/// ค่าเฉลี่ยของช่วงเวลา (null = ไม่มีให้เฉลี่ย)
Duration? averageDuration(Iterable<Duration> durations) {
  if (durations.isEmpty) return null;
  final total = durations.fold(Duration.zero, (sum, duration) => sum + duration);
  return total ~/ durations.length;
}

/// 0:02 (นาที:วินาที)
String clockText(Duration duration) =>
    '${duration.inMinutes}:${_twoDigits(duration.inSeconds.remainder(60))}';

/// 31 KB · 2.4 MB
String fileSizeText(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}

/// คุณดวงใจ รักษ์ดี → คุณดวงใจ
String firstName(String fullName) => fullName.trim().split(RegExp(r'\s+')).first;

/// ตัวอักษรแรกของชื่อ ไม่นับคำนำหน้าและสระหน้า: นางสาวมานี → ม, นายเฉลิม → ฉ
String nameInitial(String fullName) {
  var name = fullName.trim();
  for (final prefix in const ['นางสาว', 'นาง', 'นาย', 'คุณ', 'น.ส.', 'ด.ช.', 'ด.ญ.']) {
    if (name.startsWith(prefix) && name.length > prefix.length) {
      name = name.substring(prefix.length).trimLeft();
      break;
    }
  }
  final withoutLeadingVowel = name.replaceFirst(RegExp('^[เแโใไ]'), '');
  final source = withoutLeadingVowel.isEmpty ? name : withoutLeadingVowel;
  return source.isEmpty ? '?' : source.substring(0, 1).toUpperCase();
}
