class Hall {
  String name;
  int rows, cols;
  Hall(this.name, this.rows, this.cols);
  int get capacity => rows * cols;
}

class Student {
  final String name, grade, section;
  const Student(this.name, this.grade, this.section);
}

class GradeSummary {
  final String grade;
  final Set<String> sections;
  int count;
  GradeSummary(this.grade, this.sections, this.count);
}

/// ملخص: عدد الصفوف وشعب كل صف وعدد طلابه
List<GradeSummary> summarize(List<Student> students) {
  final m = <String, GradeSummary>{};
  for (final s in students) {
    final g = m.putIfAbsent(s.grade, () => GradeSummary(s.grade, {}, 0));
    g.sections.add(s.section);
    g.count++;
  }
  return m.values.toList();
}
