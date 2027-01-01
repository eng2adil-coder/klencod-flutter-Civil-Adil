import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';

class CalculatorsScreen extends StatelessWidget {
  final List<ProjectModel> projects;
  final Function(String projectId, BoqItem item) onAddToProject;

  const CalculatorsScreen({
    super.key,
    required this.projects,
    required this.onAddToProject,
  });

  @override
  Widget build(BuildContext context) {
    final calcs = [
      _CalcMeta(
        title: 'حاسبة الخرسانة (Concrete)',
        subtitle: 'أسس، أعمدة، جسور، سقوف • سمنت، رمل، حصى',
        icon: Icons.foundation,
        color: const Color(0xFF1A5276),
        builder: () => ConcreteCalcScreen(projects: projects, onAddToProject: onAddToProject),
      ),
      _CalcMeta(
        title: 'حاسبة حديد التسليح (Steel)',
        subtitle: 'حساب الوزن بالكيلو والطن حسب القطر والطول',
        icon: Icons.grid_4x4,
        color: const Color(0xFF7B241C),
        builder: () => SteelCalcScreen(projects: projects, onAddToProject: onAddToProject),
      ),
      _CalcMeta(
        title: 'حاسبة البناء (Masonry)',
        subtitle: 'طابوق جمهوري/فني، بلوك 15/20 + المونة',
        icon: Icons.view_module,
        color: const Color(0xFF9C640C),
        builder: () => MasonryCalcScreen(projects: projects, onAddToProject: onAddToProject),
      ),
      _CalcMeta(
        title: 'حاسبة الإنهاءات (Finishing)',
        subtitle: 'اللبخ، البياض، الكاشي والسيراميك، الصبغ',
        icon: Icons.format_paint,
        color: const Color(0xFF1E8449),
        builder: () => FinishingCalcScreen(projects: projects, onAddToProject: onAddToProject),
      ),
      _CalcMeta(
        title: 'الحفريات والدفن (Excavation)',
        subtitle: 'حجم الحفر والدفن مع معامل الانتفاش والقلابات',
        icon: Icons.terrain,
        color: const Color(0xFF512E5F),
        builder: () => ExcavationCalcScreen(projects: projects, onAddToProject: onAddToProject),
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: calcs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final c = calcs[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: c.color.withOpacity(0.15),
              child: Icon(c.icon, color: c.color, size: 28),
            ),
            title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(c.subtitle, style: const TextStyle(fontSize: 12)),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => c.builder())),
          ),
        );
      },
    );
  }
}

class _CalcMeta {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget Function() builder;
  _CalcMeta({required this.title, required this.subtitle, required this.icon, required this.color, required this.builder});
}

// Helper dialog to add calculated result to a project BOQ
Future<void> showAddToProjectDialog({
  required BuildContext context,
  required List<ProjectModel> projects,
  required String category,
  required String defaultTitle,
  required String details,
  required double quantity,
  required String unit,
  required Function(String projectId, BoqItem item) onAddToProject,
}) async {
  if (projects.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('أنشئ مشروعاً أولاً من تبويب المشاريع لتتمكن من الإضافة إليه')),
    );
    return;
  }
  String selectedProjectId = projects.first.id;
  final titleCtrl = TextEditingController(text: defaultTitle);
  final priceCtrl = TextEditingController(text: '0');

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة إلى جدول الكميات (BOQ)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedProjectId,
                  decoration: const InputDecoration(labelText: 'اختر المشروع', border: OutlineInputBorder()),
                  items: projects
                      .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedProjectId = v ?? selectedProjectId),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'اسم الفقرة', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'سعر الوحدة ($unit)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navyDark, foregroundColor: Colors.white),
              onPressed: () {
                final item = BoqItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  category: category,
                  title: titleCtrl.text.trim().isEmpty ? defaultTitle : titleCtrl.text.trim(),
                  details: details,
                  quantity: double.parse(quantity.toStringAsFixed(2)),
                  unit: unit,
                  unitPrice: double.tryParse(priceCtrl.text) ?? 0,
                );
                onAddToProject(selectedProjectId, item);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تمت الإضافة إلى جدول الكميات بنجاح')),
                );
              },
              child: const Text('حفظ بالمشروع'),
            ),
          ],
        ),
      ),
    ),
  );
}

// 1. Concrete Calculator
class ConcreteCalcScreen extends StatefulWidget {
  final List<ProjectModel> projects;
  final Function(String, BoqItem) onAddToProject;
  const ConcreteCalcScreen({super.key, required this.projects, required this.onAddToProject});

  @override
  State<ConcreteCalcScreen> createState() => _ConcreteCalcScreenState();
}

class _ConcreteCalcScreenState extends State<ConcreteCalcScreen> {
  final _l = TextEditingController(text: '10');
  final _w = TextEditingController(text: '10');
  final _h = TextEditingController(text: '0.20');
  final _count = TextEditingController(text: '1');
  final _waste = TextEditingController(text: '5');
  String _element = 'سقف / صبة';
  String _mix = '1:2:4';

  double? wetVol, dryVol, cementBags, sandM3, gravelM3;

  void _calculate() {
    final l = double.tryParse(_l.text) ?? 0;
    final w = double.tryParse(_w.text) ?? 0;
    final h = double.tryParse(_h.text) ?? 0;
    final count = double.tryParse(_count.text) ?? 1;
    final waste = (double.tryParse(_waste.text) ?? 5) / 100.0;

    final parts = _mix.split(':').map((e) => double.tryParse(e) ?? 1).toList();
    final sumParts = parts[0] + parts[1] + parts[2];

    final wet = l * w * h * count * (1 + waste);
    final dry = wet * 1.54; // Dry volume factor for concrete
    final cementVol = (parts[0] / sumParts) * dry;
    final bags = cementVol / 0.035; // 1 bag 50kg ~= 0.035 m3
    final sand = (parts[1] / sumParts) * dry;
    final gravel = (parts[2] / sumParts) * dry;

    setState(() {
      wetVol = wet;
      dryVol = dry;
      cementBags = bags;
      sandM3 = sand;
      gravelM3 = gravel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.##');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة الخرسانة')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _element,
              decoration: const InputDecoration(labelText: 'نوع العنصر الإنشائي', border: OutlineInputBorder()),
              items: ['أسس', 'أعمدة', 'جسور', 'سقف / صبة', 'درج']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _element = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _mix,
              decoration: const InputDecoration(labelText: 'نسبة الخلط (سمنت : رمل : حصى)', border: OutlineInputBorder()),
              items: ['1:1.5:3', '1:2:4', '1:3:6']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _mix = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_l, 'الطول (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_w, 'العرض (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_h, 'السمك/الارتفاع (م)')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_count, 'العدد')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waste, 'نسبة الهالك (%)')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navyDark,
                foregroundColor: AppTheme.gold,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('احسب الكميات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (wetVol != null) ...[
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('النتائج التقديرية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(),
                      _resRow('حجم الخرسانة الرطبة', '${f.format(wetVol)} م³'),
                      _resRow('السمنت (أكياس 50 كغم)', '${cementBags!.ceil()} كيس (${f.format(cementBags! * 0.05)} طن)'),
                      _resRow('الرمل', '${f.format(sandM3)} م³'),
                      _resRow('الحصى', '${f.format(gravelM3)} م³'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => showAddToProjectDialog(
                          context: context,
                          projects: widget.projects,
                          category: 'خرسانة',
                          defaultTitle: 'صب $_element (خلط $_mix)',
                          details: 'سمنت: ${cementBags!.ceil()} كيس، رمل: ${f.format(sandM3)} م3، حصى: ${f.format(gravelM3)} م3',
                          quantity: wetVol!,
                          unit: 'م3',
                          onAddToProject: widget.onAddToProject,
                        ),
                        icon: const Icon(Icons.add_business),
                        label: const Text('إضافة إلى مشروع (BOQ)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 2. Steel Calculator
class SteelCalcScreen extends StatefulWidget {
  final List<ProjectModel> projects;
  final Function(String, BoqItem) onAddToProject;
  const SteelCalcScreen({super.key, required this.projects, required this.onAddToProject});

  @override
  State<SteelCalcScreen> createState() => _SteelCalcScreenState();
}

class _SteelCalcScreenState extends State<SteelCalcScreen> {
  double _dia = 12;
  final _len = TextEditingController(text: '12');
  final _count = TextEditingController(text: '50');
  final _waste = TextEditingController(text: '5');
  double? weightKg, weightTon;

  void _calculate() {
    final len = double.tryParse(_len.text) ?? 0;
    final count = double.tryParse(_count.text) ?? 0;
    final waste = (double.tryParse(_waste.text) ?? 5) / 100.0;
    final wPerMeter = (_dia * _dia) / 162.2;
    final kg = wPerMeter * len * count * (1 + waste);
    setState(() {
      weightKg = kg;
      weightTon = kg / 1000.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.###');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة حديد التسليح')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<double>(
              value: _dia,
              decoration: const InputDecoration(labelText: 'قطر الشيش (ملم)', border: OutlineInputBorder()),
              items: [8.0, 10.0, 12.0, 16.0, 20.0, 25.0, 32.0]
                  .map((d) => DropdownMenuItem(value: d, child: Text('Ø ${d.toInt()} mm')))
                  .toList(),
              onChanged: (v) => setState(() => _dia = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_len, 'طول الشيش (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_count, 'العدد')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waste, 'الهالك (%)')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navyDark,
                foregroundColor: AppTheme.gold,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('احسب الوزن', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (weightKg != null) ...[
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('النتائج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(),
                      _resRow('الوزن بالكيلوغرام', '${f.format(weightKg)} كغم'),
                      _resRow('الوزن بالطن', '${f.format(weightTon)} طن'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => showAddToProjectDialog(
                          context: context,
                          projects: widget.projects,
                          category: 'حديد تسليح',
                          defaultTitle: 'حديد تسليح قطر ${_dia.toInt()} ملم',
                          details: 'الوزن: ${f.format(weightKg)} كغم (${_count.text} شيش)',
                          quantity: weightTon!,
                          unit: 'طن',
                          onAddToProject: widget.onAddToProject,
                        ),
                        icon: const Icon(Icons.add_business),
                        label: const Text('إضافة إلى مشروع (BOQ)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 3. Masonry Calculator
class MasonryCalcScreen extends StatefulWidget {
  final List<ProjectModel> projects;
  final Function(String, BoqItem) onAddToProject;
  const MasonryCalcScreen({super.key, required this.projects, required this.onAddToProject});

  @override
  State<MasonryCalcScreen> createState() => _MasonryCalcScreenState();
}

class _MasonryCalcScreenState extends State<MasonryCalcScreen> {
  final _l = TextEditingController(text: '10');
  final _h = TextEditingController(text: '3');
  final _deduct = TextEditingController(text: '2');
  final _waste = TextEditingController(text: '5');
  String _type = 'طابوق جمهوري (جدار 24 سم)';
  double? netArea, unitCount, cementBags, sandM3;

  void _calculate() {
    final l = double.tryParse(_l.text) ?? 0;
    final h = double.tryParse(_h.text) ?? 0;
    final deduct = double.tryParse(_deduct.text) ?? 0;
    final waste = (double.tryParse(_waste.text) ?? 5) / 100.0;
    final area = ((l * h) - deduct).clamp(0.0, double.infinity);

    double perM2 = 105; // 24cm brick wall approx 105 bricks/m2
    double mortarPerM2 = 0.06;
    if (_type.contains('12 سم')) {
      perM2 = 52;
      mortarPerM2 = 0.03;
    } else if (_type.contains('بلوك')) {
      perM2 = 12.5;
      mortarPerM2 = 0.025;
    }

    final units = area * perM2 * (1 + waste);
    final mortarDry = area * mortarPerM2 * 1.33;
    final bags = (mortarDry / 5.0) / 0.035; // 1:4 mortar
    final sand = mortarDry * (4.0 / 5.0);

    setState(() {
      netArea = area;
      unitCount = units;
      cementBags = bags;
      sandM3 = sand;
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.##');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة البناء (طابوق وبلوك)')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'نوع البناء', border: OutlineInputBorder()),
              items: [
                'طابوق جمهوري (جدار 24 سم)',
                'طابوق جمهوري (جدار 12 سم)',
                'بلوك كونكريتي (15 سم)',
                'بلوك كونكريتي (20 سم)',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_l, 'طول الجدار (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_h, 'ارتفاع الجدار (م)')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_deduct, 'خصم الفتحات (م²)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waste, 'الهالك (%)')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navyDark,
                foregroundColor: AppTheme.gold,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('احسب الكميات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (netArea != null) ...[
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('النتائج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(),
                      _resRow('المساحة الصافية', '${f.format(netArea)} م²'),
                      _resRow('عدد الطابوق / البلوك', '${unitCount!.ceil()} قطعة'),
                      _resRow('سمنت المونة (1:4)', '${cementBags!.ceil()} كيس'),
                      _resRow('رمل المونة', '${f.format(sandM3)} م³'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => showAddToProjectDialog(
                          context: context,
                          projects: widget.projects,
                          category: 'بناء',
                          defaultTitle: _type,
                          details: 'العدد: ${unitCount!.ceil()}، سمنت: ${cementBags!.ceil()} كيس',
                          quantity: netArea!,
                          unit: 'م2',
                          onAddToProject: widget.onAddToProject,
                        ),
                        icon: const Icon(Icons.add_business),
                        label: const Text('إضافة إلى مشروع (BOQ)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 4. Finishing Calculator
class FinishingCalcScreen extends StatefulWidget {
  final List<ProjectModel> projects;
  final Function(String, BoqItem) onAddToProject;
  const FinishingCalcScreen({super.key, required this.projects, required this.onAddToProject});

  @override
  State<FinishingCalcScreen> createState() => _FinishingCalcScreenState();
}

class _FinishingCalcScreenState extends State<FinishingCalcScreen> {
  String _mode = 'اللبخ (سمنت ورمل)';
  final _area = TextEditingController(text: '100');
  final _param = TextEditingController(text: '2'); // thickness cm, box m2, or coats
  final _waste = TextEditingController(text: '10');
  String? resultText;
  double? calcQty;
  String calcUnit = 'م2';

  void _calculate() {
    final area = double.tryParse(_area.text) ?? 0;
    final p = double.tryParse(_param.text) ?? 1;
    final waste = (double.tryParse(_waste.text) ?? 10) / 100.0;
    final f = NumberFormat('#,##0.##');

    if (_mode == 'اللبخ (سمنت ورمل)') {
      final volDry = area * (p / 100.0) * 1.33 * (1 + waste);
      final bags = (volDry / 4.0) / 0.035; // 1:3 plaster
      final sand = volDry * (3.0 / 4.0);
      resultText = 'السمنت: ${bags.ceil()} كيس
الرمل: ${f.format(sand)} م³';
      calcQty = area;
      calcUnit = 'م2';
    } else if (_mode == 'الكاشي والسيراميك') {
      final totalArea = area * (1 + waste);
      final boxes = (totalArea / (p > 0 ? p : 1.44)).ceil();
      resultText = 'المساحة مع الهالك: ${f.format(totalArea)} م²
عدد الكراتين: $boxes كرتون';
      calcQty = totalArea;
      calcUnit = 'م2';
    } else {
      // Painting: 1 liter covers ~10 m2 per coat
      final liters = (area * p / 10.0) * (1 + waste);
      final buckets = (liters / 18.0).ceil();
      resultText = 'كمية الصبغ: ${f.format(liters)} لتر
عدد الدبات (18 لتر): $buckets دبة';
      calcQty = area;
      calcUnit = 'م2';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    String paramLabel = 'السمك (سم)';
    if (_mode == 'الكاشي والسيراميك') paramLabel = 'تغطية الكرتون الواحد (م²)';
    if (_mode == 'الصبغ') paramLabel = 'عدد القاطات (الأوجه)';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة الإنهاءات')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _mode,
              decoration: const InputDecoration(labelText: 'نوع الإنهاء', border: OutlineInputBorder()),
              items: ['اللبخ (سمنت ورمل)', 'الكاشي والسيراميك', 'الصبغ']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _mode = v!;
                  if (_mode == 'اللبخ (سمنت ورمل)') _param.text = '2';
                  if (_mode == 'الكاشي والسيراميك') _param.text = '1.44';
                  if (_mode == 'الصبغ') _param.text = '2';
                  resultText = null;
                });
              },
            ),
            const SizedBox(height: 12),
            _numField(_area, 'المساحة الإجمالية (م²)'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _numField(_param, paramLabel)),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waste, 'الهالك (%)')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navyDark,
                foregroundColor: AppTheme.gold,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('احسب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (resultText != null) ...[
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('النتائج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(),
                      Text(resultText!, style: const TextStyle(fontSize: 15, height: 1.6)),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => showAddToProjectDialog(
                          context: context,
                          projects: widget.projects,
                          category: 'إنهاءات',
                          defaultTitle: _mode,
                          details: resultText!.replaceAll('\n', ' | '),
                          quantity: calcQty!,
                          unit: calcUnit,
                          onAddToProject: widget.onAddToProject,
                        ),
                        icon: const Icon(Icons.add_business),
                        label: const Text('إضافة إلى مشروع (BOQ)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 5. Excavation Calculator
class ExcavationCalcScreen extends StatefulWidget {
  final List<ProjectModel> projects;
  final Function(String, BoqItem) onAddToProject;
  const ExcavationCalcScreen({super.key, required this.projects, required this.onAddToProject});

  @override
  State<ExcavationCalcScreen> createState() => _ExcavationCalcScreenState();
}

class _ExcavationCalcScreenState extends State<ExcavationCalcScreen> {
  final _l = TextEditingController(text: '15');
  final _w = TextEditingController(text: '10');
  final _d = TextEditingController(text: '1.5');
  final _swell = TextEditingController(text: '25');
  double? bankVol, looseVol, trucks;

  void _calculate() {
    final l = double.tryParse(_l.text) ?? 0;
    final w = double.tryParse(_w.text) ?? 0;
    final d = double.tryParse(_d.text) ?? 0;
    final swell = (double.tryParse(_swell.text) ?? 25) / 100.0;
    final bank = l * w * d;
    final loose = bank * (1 + swell);
    setState(() {
      bankVol = bank;
      looseVol = loose;
      trucks = loose / 16.0; // Standard 16 m3 dump truck
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.##');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة الحفريات والدفن')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(child: _numField(_l, 'الطول (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_w, 'العرض (م)')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_d, 'العمق (م)')),
              ],
            ),
            const SizedBox(height: 12),
            _numField(_swell, 'معامل الانتفاش للتربة (%)'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navyDark,
                foregroundColor: AppTheme.gold,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('احسب الحجم', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (bankVol != null) ...[
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('النتائج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(),
                      _resRow('الحجم الهندسي (في الموقع)', '${f.format(bankVol)} م³'),
                      _resRow('الحجم المنفوش (للنقل)', '${f.format(looseVol)} م³'),
                      _resRow('عدد القلابات (سعة 16 م³)', '${trucks!.ceil()} قلاب'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => showAddToProjectDialog(
                          context: context,
                          projects: widget.projects,
                          category: 'حفريات',
                          defaultTitle: 'أعمال حفر ترابية',
                          details: 'الحجم المنفوش: ${f.format(looseVol)} م3 (~${trucks!.ceil()} قلاب)',
                          quantity: bankVol!,
                          unit: 'م3',
                          onAddToProject: widget.onAddToProject,
                        ),
                        icon: const Icon(Icons.add_business),
                        label: const Text('إضافة إلى مشروع (BOQ)'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _numField(TextEditingController c, String label) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );

Widget _resRow(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
