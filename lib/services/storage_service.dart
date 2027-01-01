import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';

class StorageService {
  static const String _projectsKey = 'civil_adil_projects_v1';
  static const String _darkModeKey = 'civil_adil_dark_mode';
  static const String _engineerNameKey = 'civil_adil_engineer_name';
  static const String _officeTitleKey = 'civil_adil_office_title';

  static Future<List<ProjectModel>> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_projectsKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded
        .map((e) => ProjectModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> saveProjects(List<ProjectModel> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(projects.map((e) => e.toMap()).toList());
    await prefs.setString(_projectsKey, encoded);
  }

  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  static Future<String> loadEngineerName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_engineerNameKey) ?? 'المهندس عادل محمد';
  }

  static Future<void> saveEngineerName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_engineerNameKey, name);
  }

  static Future<String> loadOfficeTitle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_officeTitleKey) ?? 'مهندس مدني - بناء وإنشاءات';
  }

  static Future<void> saveOfficeTitle(String title) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_officeTitleKey, title);
  }
}
