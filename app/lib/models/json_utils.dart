// ตัวช่วยอ่านค่าจาก JSON ที่เซิร์ฟเวอร์ตอบมา
// ช่องไหนไม่มีหรือเป็น null จะได้ค่าว่างแทน แอปจึงไม่ล้ม

int asInt(Object? value) => (value as num?)?.toInt() ?? 0;

double? asDouble(Object? value) => (value as num?)?.toDouble();

String asText(Object? value) => value as String? ?? '';

bool asBool(Object? value) => value as bool? ?? false;

/// แปลงเป็นเวลาของเครื่องเสมอ เพราะเซิร์ฟเวอร์อาจตอบเป็นเวลาสากล (UTC) ซึ่งช้ากว่าไทย 7 ชั่วโมง
DateTime? asDate(Object? value) => value == null ? null : DateTime.parse(value as String).toLocal();
