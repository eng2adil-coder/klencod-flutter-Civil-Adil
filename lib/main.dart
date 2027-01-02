import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'models/project_model.dart';
import 'screens/calculators_screen.dart';
import 'screens/project_detail_screen.dart';
import 'screens/tools_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CivilAdilApp());
}

class CivilAdilApp extends StatefulWidget {
  const CivilAdilApp({super.key});

  @override
  State<CivilAdilApp> createState() => _CivilAdilAppState();
}

class _CivilAdilAppState extends State<CivilAdilApp> {
  bool _isDark = false;
  String _engineerName = 'المهندس عادل محمد';
  String _officeTitle = 'مهندس مدني - بناء وإنشاءات';
  List<ProjectModel> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final dark = await StorageService.loadDarkMode();
    final name = await StorageService.loadEngineerName();
    final title = await StorageService.loadOfficeTitle();
    final projects = await StorageService.loadProjects();
    setState(() {
      _isDark = dark;
      _engineerName = name;
      _officeTitle = title;
      _projects = projects;
    });
  }

  Future<void> _saveProjects() async {
    await StorageService.saveProjects(_projects);
    setState(() {});
  }

  void _addBoqToProject(String projectId, BoqItem item) {
    final idx = _projects.indexWhere((p) => p.id == projectId);
    if (idx != -1) {
      _projects[idx].items.add(item);
      _saveProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Civil Adil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeShell(
          projects: _projects,
          isDark: _isDark,
          engineerName: _engineerName,
          officeTitle: _officeTitle,
          onSaveProjects: _saveProjects,
          onAddBoqToProject: _addBoqToProject,
          onToggleTheme: (val) async {
            setState(() => _isDark = val);
            await StorageService.saveDarkMode(val);
          },
          onUpdateProfile: (name, title) async {
            setState(() {
              _engineerName = name;
              _officeTitle = title;
            });
            await StorageService.saveEngineerName(name);
            await StorageService.saveOfficeTitle(title);
          },
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final List<ProjectModel> projects;
  final bool isDark;
  final String engineerName;
  final String officeTitle;
  final Future<void> Function() onSaveProjects;
  final Function(String, BoqItem) onAddBoqToProject;
  final ValueChanged<bool> onToggleTheme;
  final Function(String, String) onUpdateProfile;

  const HomeShell({
    super.key,
    required this.projects,
    required this.isDark,
    required this.engineerName,
    required this.officeTitle,
    required this.onSaveProjects,
    required this.onAddBoqToProject,
    required this.onToggleTheme,
    required this.onUpdateProfile,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  Future<void> _createProjectDialog() async {
    final nameCtrl = TextEditingController();
    final clientCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final areaCtrl = TextEditingController(text: '200');
    final rateCtrl = TextEditingController(text: '1500');
    final contCtrl = TextEditingController(text: '10');
    String currency = 'IQD';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إنشاء مشروع هندسي جديد'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المشروع', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: clientCtrl, decoration: const InputDecoration(labelText: 'اسم المالك / العميل', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'الموقع', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: areaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المساحة (م²)', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: currency,
                          decoration: const InputDecoration(labelText: 'العملة', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: 'IQD', child: Text('دينار عراقي')),
                            DropdownMenuItem(value: 'USD', child: Text('دولار (\$)')),
                          ],
                          onChanged: (v) => setState(() => currency = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الصرف', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: contCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الاحتياط %', border: OutlineInputBorder()))),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.navyDark, foregroundColor: Colors.white),
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  widget.projects.insert(
                    0,
                    ProjectModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameCtrl.text.trim(),
                      clientName: clientCtrl.text.trim(),
                      location: locCtrl.text.trim(),
                      area: double.tryParse(areaCtrl.text) ?? 0,
                      currency: currency,
                      exchangeRate: double.tryParse(rateCtrl.text) ?? 1500,
                      contingencyPercent: double.tryParse(contCtrl.text) ?? 10,
                      createdAt: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                    ),
                  );
                  widget.onSaveProjects();
                  Navigator.pop(ctx);
                },
                child: const Text('إنشاء'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat('#,##0.##');
    final titles = ['مشاريعي • Civil Adil', 'حاسبات الكميات الهندسية', 'أدوات الموقع والإعدادات'];

    Widget body;
    if (_tabIndex == 0) {
      body = widget.projects.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.engineering, size: 72, color: AppTheme.gold.withOpacity(0.8)),
                  const SizedBox(height: 16),
                  const Text('أهلاً بك في Civil Adil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('اضغط على (+) لإنشاء أول مشروع هندسي'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: widget.projects.length,
              itemBuilder: (ctx, i) {
                final p = widget.projects[i];
                final curr = p.currency == 'IQD' ? 'د.ع' : '\$';
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.navyDark,
                      child: const Icon(Icons.apartment, color: AppTheme.gold),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Text('${p.clientName} • ${p.location}\nالفقرات: ${p.items.length} • الإجمالي: ${f.format(p.grandTotal)} $curr'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        widget.projects.removeAt(i);
                        widget.onSaveProjects();
                      },
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailScreen(
                          project: p,
                          engineerName: widget.engineerName,
                          officeTitle: widget.officeTitle,
                          onChanged: widget.onSaveProjects,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
    } else if (_tabIndex == 1) {
      body = CalculatorsScreen(
        projects: widget.projects,
        onAddToProject: widget.onAddBoqToProject,
      );
    } else {
      body = ToolsScreen(
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
        engineerName: widget.engineerName,
        officeTitle: widget.officeTitle,
        onUpdateProfile: widget.onUpdateProfile,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(titles[_tabIndex])),
      body: body,
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _createProjectDialog,
              icon: const Icon(Icons.add),
              label: const Text('مشروع جديد', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.folder_special), label: 'المشاريع'),
          NavigationDestination(icon: Icon(Icons.calculate), label: 'الحاسبات'),
          NavigationDestination(icon: Icon(Icons.build), label: 'الأدوات'),
        ],
      ),
    );
  }
}