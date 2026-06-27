import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/models/grade_record.dart';

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, List<GradeRecord>>((ref) {
  return AnalyticsNotifier();
});

class AnalyticsNotifier extends StateNotifier<List<GradeRecord>> {
  AnalyticsNotifier() : super([]) {
    loadGrades();
  }

  void loadGrades() {
    final list = HiveService.getList(HiveService.gradeBox);
    if (list.isNotEmpty) {
      state = list.map((m) => GradeRecord.fromMap(m)).toList();
    } else {
      // Seed default grade records for current semester (Semester 4)
      final seedList = [
        const GradeRecord(
          id: 'grd_oop',
          courseCode: 'CS-301',
          courseName: 'OOP',
          credits: 3,
          grade: 'A-',
          marksScored: 86.5,
          targetGrade: 'A',
        ),
        const GradeRecord(
          id: 'grd_dsa',
          courseCode: 'CS-302',
          courseName: 'Data Structures',
          credits: 4,
          grade: 'B+',
          marksScored: 79.0,
          targetGrade: 'A',
        ),
        const GradeRecord(
          id: 'grd_dbms',
          courseCode: 'CS-304',
          courseName: 'Database Systems',
          credits: 3,
          grade: 'A',
          marksScored: 91.0,
          targetGrade: 'A',
        ),
        const GradeRecord(
          id: 'grd_calc',
          courseCode: 'MT-201',
          courseName: 'Calculus III',
          credits: 3,
          grade: 'B',
          marksScored: 74.0,
          targetGrade: 'A-',
        ),
      ];
      saveGrades(seedList);
    }
  }

  Future<void> saveGrades(List<GradeRecord> list) async {
    state = list;
    final mapList = list.map((g) => g.toMap()).toList();
    await HiveService.saveList(HiveService.gradeBox, mapList);
  }

  Future<void> addGrade(GradeRecord record) async {
    final updated = [...state, record];
    await saveGrades(updated);
  }

  Future<void> updateGrade(
    String id, {
    String? grade,
    double? marksScored,
    String? targetGrade,
    int? credits,
  }) async {
    final updated = state.map((g) {
      if (g.id == id) {
        return g.copyWith(
          grade: grade,
          marksScored: marksScored,
          targetGrade: targetGrade,
          credits: credits,
        );
      }
      return g;
    }).toList();
    await saveGrades(updated);
  }

  Future<void> deleteGrade(String id) async {
    final updated = state.where((g) => g.id != id).toList();
    await saveGrades(updated);
  }

  // Calculate current Semester GPA
  double get currentSemesterGpa {
    if (state.isEmpty) return 0.0;
    double totalPoints = 0.0;
    int totalCredits = 0;
    for (final r in state) {
      totalPoints += r.gpaPoints * r.credits;
      totalCredits += r.credits;
    }
    if (totalCredits == 0) return 0.0;
    return totalPoints / totalCredits;
  }

  // Calculate simulated/target Semester GPA
  double get targetSemesterGpa {
    if (state.isEmpty) return 0.0;
    double totalPoints = 0.0;
    int totalCredits = 0;
    for (final r in state) {
      totalPoints += r.targetGpaPoints * r.credits;
      totalCredits += r.credits;
    }
    if (totalCredits == 0) return 0.0;
    return totalPoints / totalCredits;
  }

  // Historical CGPA Trend data (Semester 1 to Semester 4)
  List<double> getHistoricalGpas() {
    return [
      3.62, // Sem 1
      3.75, // Sem 2
      3.58, // Sem 3
      currentSemesterGpa == 0.0 ? 3.70 : currentSemesterGpa, // Sem 4
    ];
  }
}
