import 'package:flutter_test/flutter_test.dart';
import 'package:exam_seating/models.dart';
import 'package:exam_seating/seating.dart';

void main() {
  test('no same-grade neighbours', () {
    final st = <Student>[
      for (var i = 0; i < 20; i++) Student('أ$i', 'التاسع', 'ا'),
      for (var i = 0; i < 20; i++) Student('ب$i', 'العاشر', 'ا'),
      for (var i = 0; i < 20; i++) Student('ج$i', 'الحادي عشر', 'ا'),
    ];
    final res = distribute([Hall('1', 5, 6), Hall('2', 5, 6)], st);
    expect(res.unplaced, isEmpty);
    for (final p in res.halls) {
      for (var r = 0; r < p.hall.rows; r++) {
        for (var c = 0; c < p.hall.cols; c++) {
          final s = p.grid[r][c];
          if (s == null) continue;
          if (c + 1 < p.hall.cols) expect(p.grid[r][c + 1]?.grade, isNot(s.grade));
          if (r + 1 < p.hall.rows) expect(p.grid[r + 1][c]?.grade, isNot(s.grade));
        }
      }
    }
  });
}
