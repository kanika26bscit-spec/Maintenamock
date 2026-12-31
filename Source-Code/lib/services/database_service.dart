import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/maintenance_task.dart';

class DatabaseService {
  static const _tasksKey = 'db_maintenance_tasks_v1';

  Future<List<MaintenanceTask>> loadTasks(List<MaintenanceTask> fallback) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_tasksKey);
      if (raw == null || raw.isEmpty) return fallback;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => MaintenanceTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return fallback;
    }
  }

  Future<bool> saveTasks(List<MaintenanceTask> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
      return await prefs.setString(_tasksKey, encoded);
    } catch (_) {
      return false;
    }
  }
}
