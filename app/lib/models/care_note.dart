/// ประเภทของบันทึก code คือค่าที่ส่งให้เซิร์ฟเวอร์ label คือข้อความบนจอ
enum CareNoteCategory {
  vital('vital', 'วัดสัญญาณชีพ'),
  foodMed('food_med', 'อาหาร / ยา'),
  symptom('symptom', 'อาการ'),
  other('other', 'อื่น ๆ');

  const CareNoteCategory(this.code, this.label);
  final String code;
  final String label;

  static CareNoteCategory fromCode(String code) =>
      values.firstWhere((category) => category.code == code, orElse: () => other);
}

/// บันทึกการดูแลหนึ่งรายการ
class CareNote {
  const CareNote({
    required this.id,
    required this.patientId,
    required this.category,
    required this.notedAt,
    required this.detail,
    required this.authorId,
    required this.authorName,
    this.isPending = false,
  });

  final int id;
  final int patientId;
  final CareNoteCategory category;
  final DateTime notedAt;
  final String detail;
  final int authorId;
  final String authorName;

  /// true = บันทึกไว้ในเครื่องแล้ว แต่ยังไม่ได้ส่งขึ้นเซิร์ฟเวอร์
  final bool isPending;
}
