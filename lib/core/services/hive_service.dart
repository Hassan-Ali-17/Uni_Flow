import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String userBox = 'user_box';
  static const String timetableBox = 'timetable_box';
  static const String assignmentBox = 'assignment_box';
  static const String attendanceBox = 'attendance_box';
  static const String gradeBox = 'grade_box';

  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Open necessary boxes
    await Hive.openBox(userBox);
    await Hive.openBox(timetableBox);
    await Hive.openBox(assignmentBox);
    await Hive.openBox(attendanceBox);
    await Hive.openBox(gradeBox);
  }

  // Save list of maps
  static Future<void> saveList(String boxName, List<Map<String, dynamic>> items) async {
    final box = Hive.box(boxName);
    await box.clear();
    for (int i = 0; i < items.length; i++) {
      await box.put(items[i]['id'] ?? i.toString(), items[i]);
    }
  }

  // Get list of maps
  static List<Map<String, dynamic>> getList(String boxName) {
    final box = Hive.box(boxName);
    return box.values.map((item) {
      if (item is Map) {
        return Map<String, dynamic>.from(item);
      }
      return <String, dynamic>{};
    }).toList();
  }

  // Save individual map
  static Future<void> saveItem(String boxName, String key, Map<String, dynamic> item) async {
    final box = Hive.box(boxName);
    await box.put(key, item);
  }

  // Get individual map
  static Map<String, dynamic>? getItem(String boxName, String key) {
    final box = Hive.box(boxName);
    final data = box.get(key);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  // Delete item
  static Future<void> deleteItem(String boxName, String key) async {
    final box = Hive.box(boxName);
    await box.delete(key);
  }

  // Clear box
  static Future<void> clearBox(String boxName) async {
    final box = Hive.box(boxName);
    await box.clear();
  }
}
