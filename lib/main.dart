import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'models.dart';
import 'seating.dart';
import 'importer.dart';
import 'about.dart';

class AppState extends ChangeNotifier {
  final halls = <Hall>[];
  List<Student> students = [];
  SeatingResult? result;
  bool diagonal = false;
  void changed() => notifyListeners();
  int get capacity => halls.fold(0, (a, h) => a + h.capacity);
}

final app = AppState();

void main() => runApp(const ExamSeatingApp());

class ExamSeatingApp extends StatelessWidget {
  const ExamSeatingApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'توزيع الطلاب على القاعات الامتحانية',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          useMaterial3: true,
          // fontFamily: 'Cairo',
        ),
        builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  bool extended = true;
  static const items = [
    (Icons.meeting_room, 'القاعات'),
    (Icons.upload_file, 'الطلاب'),
    (Icons.auto_awesome, 'التوزيع'),
    (Icons.archive, 'الأرشيف'),
    (Icons.info, 'حول'),
  ];
  Widget page() => switch (i) {
        0 => const HallsPage(),
        1 => const StudentsPage(),
        2 => const DistributePage(),
        4 => const AboutPage(),
        _ => Center(child: Text('${items[i].$2}: تُبنى في المرحلة 3 و4')),
      };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 800;
    final body = Column(children: [
      Expanded(child: ListenableBuilder(listenable: app, builder: (_, __) => page())),
      const CreditFooter(),
    ]);
    return Scaffold(
      appBar: AppBar(
        title: Text(items[i].$2),
        leading: wide
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => setState(() => extended = !extended))
            : null,
      ),
      drawer: wide
          ? null
          : NavigationDrawer(
              selectedIndex: i,
              onDestinationSelected: (v) {
                setState(() => i = v);
                Navigator.pop(context);
              },
              children: [
                const SizedBox(height: 16),
                for (final e in items)
                  NavigationDrawerDestination(icon: Icon(e.$1), label: Text(e.$2)),
              ],
            ),
      body: wide
          ? Row(children: [
              NavigationRail(
                extended: extended,
                selectedIndex: i,
                onDestinationSelected: (v) => setState(() => i = v),
                destinations: [
                  for (final e in items)
                    NavigationRailDestination(icon: Icon(e.$1), label: Text(e.$2)),
                ],
              ),
              Expanded(child: body),
            ])
          : body,
    );
  }
}

class HallsPage extends StatelessWidget {
  const HallsPage({super.key});

  Future<void> _edit(BuildContext ctx, [Hall? h]) async {
    final n = TextEditingController(text: h?.name ?? 'قاعة ${app.halls.length + 1}');
    final r = TextEditingController(text: '${h?.rows ?? 5}');
    final c = TextEditingController(text: '${h?.cols ?? 6}');
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(h == null ? 'إضافة قاعة' : 'تعديل القاعة'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, decoration: const InputDecoration(labelText: 'اسم القاعة')),
          TextField(controller: r, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'عدد الصفوف (المقاعد طولاً)')),
          TextField(controller: c, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'عدد الأعمدة (المقاعد عرضاً)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (ok != true) return;
    final rows = int.tryParse(r.text) ?? 0, cols = int.tryParse(c.text) ?? 0;
    if (rows < 1 || cols < 1) return;
    if (h == null) {
      app.halls.add(Hall(n.text, rows, cols));
    } else {
      h..name = n.text..rows = rows..cols = cols;
    }
    app.result = null;
    app.changed();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add), label: const Text('قاعة')),
        body: Column(children: [
          ListTile(
            title: Text('عدد القاعات: ${app.halls.length}'),
            subtitle: Text('السعة الكلية: ${app.capacity} مقعداً'),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(children: [
              for (final h in app.halls)
                ListTile(
                  leading: const Icon(Icons.meeting_room),
                  title: Text(h.name),
                  subtitle: Text('${h.rows} × ${h.cols} = ${h.capacity} مقعد'),
                  onTap: () => _edit(context, h),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      app.halls.remove(h);
                      app.result = null;
                      app.changed();
                    },
                  ),
                ),
            ]),
          ),
        ]),
      );
}

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  Future<void> _pick(BuildContext ctx) async {
    final f = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['xlsx', 'csv'], withData: true);
    if (f == null || f.files.single.bytes == null) return;
    try {
      app.students = importStudents(f.files.single.name, f.files.single.bytes!);
      app.result = null;
      app.changed();
    } catch (e) {
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('تعذّر الاستيراد: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sum = summarize(app.students);
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('ملف Excel (xlsx) أو CSV بالأعمدة: الاسم | الصف | الشعبة'),
      const SizedBox(height: 8),
      FilledButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.upload_file), label: const Text('استيراد ملف')),
      const SizedBox(height: 16),
      if (sum.isNotEmpty) ...[
        Text('عدد الصفوف: ${sum.length} — إجمالي الطلاب: ${app.students.length}'
            ' — السعة: ${app.capacity}',
            style: Theme.of(context).textTheme.titleMedium),
        if (app.students.length > app.capacity)
          const Text('⚠ عدد الطلاب أكبر من سعة القاعات!',
              style: TextStyle(color: Colors.red)),
        const SizedBox(height: 8),
        DataTable(columns: const [
          DataColumn(label: Text('الصف')),
          DataColumn(label: Text('الشعب')),
          DataColumn(label: Text('الطلاب'), numeric: true),
        ], rows: [
          for (final g in sum)
            DataRow(cells: [
              DataCell(Text(g.grade)),
              DataCell(Text('${g.sections.length}')),
              DataCell(Text('${g.count}')),
            ]),
        ]),
      ],
    ]);
  }
}

Color _color(String g) =>
    Colors.primaries[g.hashCode.abs() % Colors.primaries.length].shade200;

class DistributePage extends StatelessWidget {
  const DistributePage({super.key});
  @override
  Widget build(BuildContext context) {
    final res = app.result;
    return ListView(padding: const EdgeInsets.all(16), children: [
      SwitchListTile(
        title: const Text('منع التجاور القطري أيضاً'),
        value: app.diagonal,
        onChanged: (v) { app.diagonal = v; app.changed(); },
      ),
      FilledButton.icon(
        icon: const Icon(Icons.auto_awesome),
        label: const Text('وزّع الطلاب'),
        onPressed: app.halls.isEmpty || app.students.isEmpty
            ? null
            : () {
                app.result = distribute(app.halls, app.students, diagonal: app.diagonal);
                app.changed();
              },
      ),
      if (res != null) ...[
        const SizedBox(height: 12),
        if (res.unplaced.isNotEmpty)
          Text('⚠ تعذّر إجلاس ${res.unplaced.length} طالباً دون مخالفة الشرط',
              style: const TextStyle(color: Colors.red)),
        for (final p in res.halls) ...[
          const SizedBox(height: 12),
          Text(p.hall.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final row in p.grid)
            Row(children: [
              for (final s in row)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(1.5),
                    padding: const EdgeInsets.all(3),
                    height: 46,
                    color: s == null ? Colors.grey.shade200 : _color(s.grade),
                    child: Center(
                      child: Text(s == null ? '' : '${s.name}\n${s.grade}',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                ),
            ]),
        ],
      ],
    ]);
  }
}
