import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'models.dart';

const _nameKeys = ['الاسم', 'اسم الطالب', 'name'];
const _gradeKeys = ['الصف', 'grade', 'class'];
const _sectionKeys = ['الشعبة', 'شعبة', 'section'];

List<Student> _fromRows(List<List<String>> rows) {
  rows = rows.where((r) => r.any((c) => c.trim().isNotEmpty)).toList();
  if (rows.isEmpty) return [];
  var n = 0, g = 1, s = 2, start = 0;
  final head = rows.first.map((e) => e.trim().toLowerCase()).toList();
  int find(List<String> keys) => head.indexWhere(keys.contains);
  if (find(_gradeKeys) >= 0) {
    // الصف الأول عناوين
    n = find(_nameKeys) >= 0 ? find(_nameKeys) : 0;
    g = find(_gradeKeys);
    s = find(_sectionKeys) >= 0 ? find(_sectionKeys) : -1;
    start = 1;
  }
  String at(List<String> r, int i) =>
      (i >= 0 && i < r.length) ? r[i].trim() : '';
  return [
    for (final r in rows.skip(start))
      if (at(r, g).isNotEmpty)
        Student(at(r, n), at(r, g), at(r, s).isEmpty ? '1' : at(r, s))
  ];
}

/// يقرأ ملف .csv أو .xlsx حسب الامتداد. الأعمدة: الاسم، الصف، الشعبة
List<Student> importStudents(String fileName, Uint8List bytes) {
  final ext = fileName.toLowerCase().split('.').last;
  if (ext == 'csv') {
    final text = utf8.decode(bytes, allowMalformed: true).replaceAll('\uFEFF', '');
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
        .convert(text.replaceAll('\r\n', '\n'));
    return _fromRows([for (final r in rows) [for (final c in r) '$c']]);
  }
  if (ext == 'xlsx') {
    final book = Excel.decodeBytes(bytes);
    final all = <List<String>>[];
    for (final sheet in book.tables.values) {
      for (final row in sheet.rows) {
        all.add([for (final c in row) c?.value?.toString() ?? '']);
      }
    }
    return _fromRows(all);
  }
  throw const FormatException('الصيغة غير مدعومة: استخدم xlsx أو csv');
}
