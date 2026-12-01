import 'package:flutter_test/flutter_test.dart';
import 'package:exam_seating/models.dart';
import 'package:exam_seating/seating.dart';
import 'package:exam_seating/archive.dart';

void main() {
  test('archive JSON round trip', () {
    final st = [
      for (var i = 0; i < 6; i++) Student('أ$i', 'التاسع', 'ا'),
      for (var i = 0; i < 6; i++) Student('ب$i', 'العاشر', 'ب'),
    ];
    final res = distribute([Hall('1', 3, 4)], st);
    final e = ArchiveEntry.fromResult('امتحان تجريبي', st, res);
    final back = importArchive(exportArchive([e]), []);
    expect(back.length, 1);
    final r2 = back.first.toResult();
    expect(r2.unplaced.length, res.unplaced.length);
    expect(r2.halls.first.grid[0][0]?.name, res.halls.first.grid[0][0]?.name);
  });
}
