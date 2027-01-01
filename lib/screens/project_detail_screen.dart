import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/project_model.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';

class ProjectDetailScreen extends StatefulWidget {
  final ProjectModel project;
  final String engineerName;
  final String officeTitle;
  final VoidCallback onChanged;

  const ProjectDetailScreen({
    super.key,
    required this.project,
    required this.engineerName,
    required this.officeTitle,
    required this.onChanged,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _addManualItem() async {
    final titleCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'عام');
    final qtyCtrl = TextEditingController(text: '1');
    final unitCtrl = TextEditingController(text: 'م3');
    final priceCtrl = TextEditingController(text: '0');

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة فقرة جديدة للـ BOQ'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'اسم الفقرة', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'القسم (خرسانة، بناء...)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'الكمية', border: OutlineInputBorder()))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'الوحدة', border: OutlineInputBorder()))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: priceCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'سعر الوحدة', border: OutlineInputBorder())),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navyDark, foregroundColor: Colors.white),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                setState(() {
                  widget.project.items.add(BoqItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    category: catCtrl.text.trim(),
                    title: titleCtrl.text.trim(),
                    details: '',
                    quantity: double.tryParse(qtyCtrl.text) ?? 1,
                    unit: unitCtrl.text.trim(),
                    unitPrice: double.tryParse(priceCtrl.text) ?? 0,
                  ));
                });
                widget.onChanged();
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addDiaryEntry() async {
    final noteCtrl = TextEditingController();
    final expCtrl = TextEditingController(text: '0');

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة ملاحظة / مصروف يومي'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: noteCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'الملاحظة اليومية', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: expCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المصروف النثري (اختياري)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navyDark, foregroundColor: Colors.white),
              onPressed: () {
                if (noteCtrl.text.trim().isEmpty) return;
                setState(() {
                  widget.project.diary.insert(
                    0,
                    DiaryEntry(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                      note: noteCtrl.text.trim(),
                      expense: double.tryParse(expCtrl.text) ?? 0,
                    ),
                  );
                });
                widget.onChanged();
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.##');
    final curr = widget.project.currency == 'IQD' ? 'د.ع' : '\$';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.project.name),
          actions: [
            IconButton(
              tooltip: 'تصدير PDF',
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => PdfService.exportProjectBoq(
                project: widget.project,
                engineerName: widget.engineerName,
                officeTitle: widget.officeTitle,
              ),
            ),
          ],
          bottom: TabBar(
            controller: _tabCtrl,
            indicatorColor: AppTheme.gold,
            labelColor: AppTheme.gold,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(icon: Icon(Icons.table_chart), text: 'جدول الكميات (BOQ)'),
              Tab(icon: Icon(Icons.note_alt), text: 'يوميات الموقع'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            // Tab 1: BOQ
            Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.navyDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('المجموع الفرعي:', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                          Text('${f.format(widget.project.subtotal)} $curr', style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الاحتياط والأرباح (${widget.project.contingencyPercent}%):', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                          Text('${f.format(widget.project.contingencyAmount)} $curr', style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الإجمالي الكلي:', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${f.format(widget.project.grandTotal)} $curr', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 17)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: widget.project.items.isEmpty
                      ? const Center(child: Text('لا توجد فقرات بعد. أضف يدوياً أو من الحاسبات الهندسية.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: widget.project.items.length,
                          itemBuilder: (ctx, i) {
                            final item = widget.project.items[i];
                            return Card(
                              child: ListTile(
                                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${item.category} • ${f.format(item.quantity)} ${item.unit} × ${f.format(item.unitPrice)} $curr
${item.details}'),
                                isThreeLine: item.details.isNotEmpty,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${f.format(item.totalPrice)} $curr', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () {
                                        setState(() => widget.project.items.removeAt(i));
                                        widget.onChanged();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
            // Tab 2: Site Diary
            Column(
              children: [
                if (widget.project.totalDiaryExpenses > 0)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Card(
                      color: AppTheme.gold.withOpacity(0.15),
                      child: ListTile(
                        leading: const Icon(Icons.payments, color: AppTheme.navyDark),
                        title: const Text('إجمالي المصاريف النثرية'),
                        trailing: Text('${f.format(widget.project.totalDiaryExpenses)} $curr', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ),
                Expanded(
                  child: widget.project.diary.isEmpty
                      ? const Center(child: Text('لا توجد ملاحظات يومية للموقع بعد.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: widget.project.diary.length,
                          itemBuilder: (ctx, i) {
                            final d = widget.project.diary[i];
                            return Card(
                              child: ListTile(
                                title: Text(d.note),
                                subtitle: Text(d.date),
                                trailing: d.expense > 0
                                    ? Text('${f.format(d.expense)} $curr', style: const TextStyle(fontWeight: FontWeight.bold))
                                    : null,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _tabCtrl.index == 0 ? _addManualItem() : _addDiaryEntry(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
