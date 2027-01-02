import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../theme/app_theme.dart';

class ToolsScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onToggleTheme;
  final String engineerName;
  final String officeTitle;
  final Function(String name, String title) onUpdateProfile;

  const ToolsScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.engineerName,
    required this.officeTitle,
    required this.onUpdateProfile,
  });

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final _valCtrl = TextEditingController(text: '1');
  String _category = 'الأطوال';
  String _fromUnit = 'متر (m)';
  String _toUnit = 'سنتيمتر (cm)';
  double _result = 100;

  final Map<String, Map<String, double>> _units = {
    'الأطوال': {'متر (m)': 1.0, 'سنتيمتر (cm)': 0.01, 'مليمتر (mm)': 0.001, 'قدم (ft)': 0.3048, 'إنش (in)': 0.0254},
    'المساحات': {'متر مربع (m²)': 1.0, 'دونم عراقي': 2500.0, 'قدم مربع (ft²)': 0.092903, 'هكتار': 10000.0},
    'الحجوم': {'متر مكعب (m³)': 1.0, 'لتر (L)': 0.001, 'قدم مكعب (ft³)': 0.0283168},
    'الأوزان': {'طن (Ton)': 1000.0, 'كيلوغرام (kg)': 1.0, 'غرام (g)': 0.001},
  };

  void _convert() {
    final v = double.tryParse(_valCtrl.text) ?? 0;
    final map = _units[_category]!;
    final baseVal = v * map[_fromUnit]!;
    setState(() => _result = baseVal / map[_toUnit]!);
  }

  Future<void> _editProfile() async {
    final nCtrl = TextEditingController(text: widget.engineerName);
    final tCtrl = TextEditingController(text: widget.officeTitle);
    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('بيانات ترويسة التقارير (PDF)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nCtrl, decoration: const InputDecoration(labelText: 'اسم المهندس / المكتب', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'التخصص / الوصف', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navyDark, foregroundColor: Colors.white),
              onPressed: () {
                widget.onUpdateProfile(nCtrl.text.trim(), tCtrl.text.trim());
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
    final f = NumberFormat('#,##0.####');
    final currentUnits = _units[_category]!.keys.toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('محول الوحدات الهندسي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Divider(),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'الفئة', border: OutlineInputBorder()),
                  items: _units.keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                  onChanged: (v) {
                    setState(() {
                      _category = v!;
                      final keys = _units[_category]!.keys.toList();
                      _fromUnit = keys[0];
                      _toUnit = keys[1];
                      _convert();
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _valCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'القيمة', border: OutlineInputBorder()),
                  onChanged: (_) => _convert(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _fromUnit,
                        decoration: const InputDecoration(labelText: 'من', border: OutlineInputBorder()),
                        items: currentUnits.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          _fromUnit = v!;
                          _convert();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _toUnit,
                        decoration: const InputDecoration(labelText: 'إلى', border: OutlineInputBorder()),
                        items: currentUnits.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          _toUnit = v!;
                          _convert();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.navyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${f.format(_result)} $_toUnit',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('الوضع الليلي (Dark Mode)'),
                secondary: const Icon(Icons.dark_mode),
                value: widget.isDark,
                onChanged: widget.onToggleTheme,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.badge),
                title: Text(widget.engineerName),
                subtitle: Text(widget.officeTitle),
                trailing: const Icon(Icons.edit),
                onTap: _editProfile,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
