import 'dart:convert';
import 'models.dart';
import 'seating.dart';

/// سجل واحد في الأرشيف: بيانات الإدخال + نتيجة التوزيع
class ArchiveEntry {
  final String id;
  String title;
  final DateTime createdAt;
  final bool diagonal;
  final List<Hall> halls;
  final List<Student> students;
  /// لكل قاعة: شبكة من فهارس الطلاب (null = مقعد فارغ)
  final List<List<List<int?>>> layout;

  ArchiveEntry({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.diagonal,
    required this.halls,
    required this.students,
    required this.layout,
  });

  factory ArchiveEntry.fromResult(String title, List<Student> students,
      SeatingResult res, {bool diagonal = false}) {
    final idx = Map<Student, int>.identity();
    for (var i = 0; i < students.length; i++) {
      idx[students[i]] = i;
    }
    return ArchiveEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateTime.now(),
      diagonal: diagonal,
      halls: res.halls.map((p) => p.hall).toList(),
      students: students,
      layout: res.halls
          .map((p) => p.grid
              .map((row) => row.map((s) => s == null ? null : idx[s]).toList())
              .toList())
          .toList(),
    );
  }

  /// إعادة بناء النتيجة لعرضها أو طباعتها دون إعادة التوزيع
  SeatingResult toResult() {
    final plans = <HallPlan>[];
    final used = <int>{};
    for (var h = 0; h < halls.length; h++) {
      final p = HallPlan(halls[h]);
      for (var r = 0; r < halls[h].rows; r++) {
        for (var c = 0; c < halls[h].cols; c++) {
          final i = layout[h][r][c];
          if (i != null) {
            p.grid[r][c] = students[i];
            used.add(i);
          }
        }
      }
      plans.add(p);
    }
    final left = [
      for (var i = 0; i < students.length; i++)
        if (!used.contains(i)) students[i]
    ];
    return SeatingResult(plans, left);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'diagonal': diagonal,
        'halls': [
          for (final h in halls) {'name': h.name, 'rows': h.rows, 'cols': h.cols}
        ],
        'students': [
          for (final s in students)
            {'name': s.name, 'grade': s.grade, 'section': s.section}
        ],
        'layout': layout,
      };

  factory ArchiveEntry.fromJson(Map<String, dynamic> j) => ArchiveEntry(
        id: j['id'] as String,
        title: j['title'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        diagonal: j['diagonal'] as bool? ?? false,
        halls: [
          for (final h in j['halls'] as List)
            Hall(h['name'], h['rows'], h['cols'])
        ],
        students: [
          for (final s in j['students'] as List)
            Student(s['name'], s['grade'], s['section'])
        ],
        layout: [
          for (final hall in j['layout'] as List)
            [
              for (final row in hall as List)
                [for (final v in row as List) v as int?]
            ]
        ],
      );
}

const archiveFormatVersion = 1;

/// تصدير كل السجلات إلى نص JSON (يُحفظ كملف .json)
String exportArchive(List<ArchiveEntry> entries) =>
    const JsonEncoder.withIndent('  ').convert({
      'app': 'exam_seating',
      'version': archiveFormatVersion,
      'entries': entries.map((e) => e.toJson()).toList(),
    });

/// استيراد ملف JSON ودمجه مع الأرشيف الحالي (السجل ذو المعرّف نفسه لا يتكرر)
List<ArchiveEntry> importArchive(String json, List<ArchiveEntry> current) {
  final data = jsonDecode(json) as Map<String, dynamic>;
  if (data['app'] != 'exam_seating') {
    throw const FormatException('ملف أرشيف غير صالح');
  }
  final merged = {for (final e in current) e.id: e};
  for (final j in data['entries'] as List) {
    final e = ArchiveEntry.fromJson(j as Map<String, dynamic>);
    merged[e.id] = e;
  }
  return merged.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
