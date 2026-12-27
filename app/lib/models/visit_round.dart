import 'package:flutter/material.dart' show TimeOfDay;

/// รอบตรวจเยี่ยมที่ตั้งเตือนไว้ เก็บในเครื่องนี้เท่านั้น
class VisitRound {
  const VisitRound({
    this.id = 0,
    required this.patientId,
    required this.patientName,
    required this.room,
    required this.topic,
    required this.everyHours,
    required this.start,
    required this.end,
    this.enabled = true,
  }) : assert(everyHours > 0); // ถ้าเป็น 0 การคำนวณเวลาจะวนไม่จบ

  /// 0 = รอบใหม่ที่ยังไม่ได้บันทึก
  final int id;
  final int patientId;
  final String patientName;
  final String room;

  /// ทำอะไร เช่น ตรวจเยี่ยม วัดน้ำตาล
  final String topic;
  final int everyHours;
  final TimeOfDay start;
  final TimeOfDay end;
  final bool enabled;

  /// เวลาที่จะเตือนของวันนั้น เช่น ทุก 2 ชั่วโมง 08:00–12:00 ได้ 08:00 10:00 12:00
  List<DateTime> timesOn(DateTime day) {
    final last = DateTime(day.year, day.month, day.day, end.hour, end.minute);
    final times = <DateTime>[];
    var time = DateTime(day.year, day.month, day.day, start.hour, start.minute);
    while (!time.isAfter(last)) {
      times.add(time);
      time = time.add(Duration(hours: everyHours));
    }
    return times;
  }

  /// รอบถัดไปของวันนี้ (null = วันนี้ครบทุกรอบแล้ว)
  DateTime? nextTime(DateTime now) => timesOn(now).where((time) => time.isAfter(now)).firstOrNull;
}
