import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/models/course_attendance.dart';

final attendanceProvider = StateNotifierProvider<AttendanceNotifier, List<CourseAttendance>>((ref) {
  return AttendanceNotifier();
});

class AttendanceNotifier extends StateNotifier<List<CourseAttendance>> {
  AttendanceNotifier() : super([]) {
    loadAttendance();
  }

  void loadAttendance() {
    final list = HiveService.getList(HiveService.attendanceBox);
    if (list.isNotEmpty) {
      state = list.map((m) => CourseAttendance.fromMap(m)).toList();
    } else {
      // Seed default course attendances
      final seedList = [
        const CourseAttendance(
          id: 'att_oop',
          courseCode: 'CS-301',
          courseName: 'OOP',
          attendedClasses: 12,
          totalClasses: 15,
          minRequiredPercentage: 75.0,
        ),
        const CourseAttendance(
          id: 'att_dsa',
          courseCode: 'CS-302',
          courseName: 'Data Structures',
          attendedClasses: 14,
          totalClasses: 14,
          minRequiredPercentage: 75.0,
        ),
        const CourseAttendance(
          id: 'att_dbms',
          courseCode: 'CS-304',
          courseName: 'Database Systems',
          attendedClasses: 9,
          totalClasses: 12,
          minRequiredPercentage: 75.0,
        ),
        const CourseAttendance(
          id: 'att_calc',
          courseCode: 'MT-201',
          courseName: 'Calculus III',
          attendedClasses: 9,
          totalClasses: 13,
          minRequiredPercentage: 75.0,
        ),
      ];
      saveAttendance(seedList);
    }
  }

  Future<void> saveAttendance(List<CourseAttendance> list) async {
    state = list;
    final mapList = list.map((a) => a.toMap()).toList();
    await HiveService.saveList(HiveService.attendanceBox, mapList);
  }

  Future<void> incrementAttended(String id) async {
    final updated = state.map((a) {
      if (a.id == id) {
        return a.copyWith(
          attendedClasses: a.attendedClasses + 1,
          totalClasses: a.totalClasses + 1,
        );
      }
      return a;
    }).toList();
    await saveAttendance(updated);
  }

  Future<void> incrementMissed(String id) async {
    final updated = state.map((a) {
      if (a.id == id) {
        return a.copyWith(
          totalClasses: a.totalClasses + 1,
        );
      }
      return a;
    }).toList();
    await saveAttendance(updated);
  }

  Future<void> decrementAttended(String id) async {
    final updated = state.map((a) {
      if (a.id == id && a.attendedClasses > 0 && a.totalClasses > 0) {
        return a.copyWith(
          attendedClasses: a.attendedClasses - 1,
          totalClasses: a.totalClasses - 1,
        );
      }
      return a;
    }).toList();
    await saveAttendance(updated);
  }

  Future<void> decrementMissed(String id) async {
    final updated = state.map((a) {
      if (a.id == id && a.totalClasses > a.attendedClasses) {
        return a.copyWith(
          totalClasses: a.totalClasses - 1,
        );
      }
      return a;
    }).toList();
    await saveAttendance(updated);
  }

  Future<void> addCourse(CourseAttendance course) async {
    final updated = [...state, course];
    await saveAttendance(updated);
  }

  Future<void> deleteCourse(String id) async {
    final updated = state.where((a) => a.id != id).toList();
    await saveAttendance(updated);
  }

  // Get course warnings (below 75% or exactly at 75%)
  List<String> getDangerWarnings() {
    List<String> warnings = [];
    for (final a in state) {
      if (a.attendancePercentage < a.minRequiredPercentage) {
        warnings.add("${a.courseName} attendance dropped to ${a.attendancePercentage.toStringAsFixed(1)}%! Next ${a.classesToAttendToRecover} classes mandatory.");
      } else if (a.attendancePercentage == a.minRequiredPercentage) {
        warnings.add("${a.courseName} is at margin (${a.minRequiredPercentage.toStringAsFixed(0)}%). Bunking will trigger drop risk.");
      }
    }
    return warnings;
  }
}
