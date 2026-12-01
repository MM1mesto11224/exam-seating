import 'dart:math';
import 'models.dart';

class HallPlan {
  final Hall hall;
  final List<List<Student?>> grid;
  HallPlan(this.hall)
      : grid = List.generate(hall.rows, (_) => List.filled(hall.cols, null));
}

class SeatingResult {
  final List<HallPlan> halls;
  final List<Student> unplaced;
  SeatingResult(this.halls, this.unplaced);
}

/// هل يمكن وضع طالب من [grade] في (r,c)؟ يمنع نفس الصف يمين/يسار/أمام/خلف
/// (وقطرياً إذا diagonal=true)
bool _ok(HallPlan p, int r, int c, String grade, bool diagonal) {
  const d4 = [[0, 1], [0, -1], [1, 0], [-1, 0]];
  const dd = [[1, 1], [1, -1], [-1, 1], [-1, -1]];
  for (final d in [...d4, if (diagonal) ...dd]) {
    final rr = r + d[0], cc = c + d[1];
    if (rr < 0 || cc < 0 || rr >= p.hall.rows || cc >= p.hall.cols) continue;
    if (p.grid[rr][cc]?.grade == grade) return false;
  }
  return true;
}

SeatingResult _attempt(List<Hall> halls, List<Student> students,
    bool diagonal, Random rng) {
  final queues = <String, List<Student>>{};
  for (final s in students) {
    queues.putIfAbsent(s.grade, () => []).add(s);
  }
  final plans = halls.map((h) => HallPlan(h)).toList();

  // تعبئة كل قاعة: الصف الأكثر طلاباً متبقين وغير المتعارض (والتعادل عشوائي)
  for (final p in plans) {
    for (var r = 0; r < p.hall.rows; r++) {
      for (var c = 0; c < p.hall.cols; c++) {
        final grades = queues.entries.where((e) => e.value.isNotEmpty).toList();
        final tie = {for (final e in grades) e.key: rng.nextDouble()};
        grades.sort((a, b) {
          final d = b.value.length.compareTo(a.value.length);
          return d != 0 ? d : tie[a.key]!.compareTo(tie[b.key]!);
        });
        for (final g in grades) {
          if (_ok(p, r, c, g.key, diagonal)) {
            p.grid[r][c] = g.value.removeLast();
            break;
          }
        }
      }
    }
  }

  // محاولة أخيرة: ملء المقاعد الفارغة المتاحة في أي قاعة
  for (final q in queues.values) {
    for (final s in List<Student>.from(q)) {
      var placed = false;
      for (final p in plans) {
        for (var r = 0; r < p.hall.rows && !placed; r++) {
          for (var c = 0; c < p.hall.cols && !placed; c++) {
            if (p.grid[r][c] == null && _ok(p, r, c, s.grade, diagonal)) {
              p.grid[r][c] = s;
              q.remove(s);
              placed = true;
            }
          }
        }
        if (placed) break;
      }
    }
  }
  return SeatingResult(plans, queues.values.expand((e) => e).toList());
}

/// يجرّب عدة محاولات عشوائية ويعيد الأفضل (الأقل طلاباً غير مُجلَسين)
SeatingResult distribute(List<Hall> halls, List<Student> students,
    {bool diagonal = false, int attempts = 200}) {
  final rng = Random(7);
  SeatingResult? best;
  for (var i = 0; i < attempts; i++) {
    final r = _attempt(halls, students, diagonal, rng);
    if (best == null || r.unplaced.length < best.unplaced.length) best = r;
    if (best.unplaced.isEmpty) break;
  }
  return best!;
}
