import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/hive_service.dart';
import '../../../../core/services/ocr_service.dart';
import '../../domain/models/assignment.dart';

final assignmentsProvider = StateNotifierProvider<AssignmentsNotifier, List<Assignment>>((ref) {
  return AssignmentsNotifier();
});

class AssignmentsNotifier extends StateNotifier<List<Assignment>> {
  AssignmentsNotifier() : super([]) {
    loadAssignments();
  }

  void loadAssignments() {
    final list = HiveService.getList(HiveService.assignmentBox);
    if (list.isNotEmpty) {
      state = list.map((m) => Assignment.fromMap(m)).toList();
    } else {
      // Seed default assignments
      final now = DateTime.now();
      final seedList = [
        Assignment(
          id: 'asg_oop_quiz',
          title: 'Quiz 2: Object-Oriented Design',
          courseName: 'OOP',
          dueDate: now.add(const Duration(days: 1)),
          weightage: 15.0,
          submissionPlatform: 'LMS',
          isCompleted: false,
          effortScore: 2,
          impactScore: 4,
          description: 'Study Chapter 4 & 5. Focus on polymorphism and inheritance.',
        ),
        Assignment(
          id: 'asg_dsa_impl',
          title: 'Stack & Queue Implementation',
          courseName: 'Data Structures',
          dueDate: now.add(const Duration(days: 4)),
          weightage: 10.0,
          submissionPlatform: 'Github',
          isCompleted: false,
          effortScore: 4,
          impactScore: 3,
          description: 'Implement generic Stack and Queue in Java/C++ without standard libraries.',
        ),
        Assignment(
          id: 'asg_dbms_sql',
          title: 'SQL Assignment 3',
          courseName: 'Database Systems',
          dueDate: now.add(const Duration(days: 7)),
          weightage: 10.0,
          submissionPlatform: 'Portal',
          isCompleted: false,
          effortScore: 3,
          impactScore: 3,
          description: 'Optimize nested SQL queries and index creation.',
        ),
        Assignment(
          id: 'asg_calc_sheet',
          title: 'Calculus Worksheet 1',
          courseName: 'Calculus III',
          dueDate: now.add(const Duration(days: 10)),
          weightage: 5.0,
          submissionPlatform: 'In-Class',
          isCompleted: true,
          effortScore: 2,
          impactScore: 2,
          description: 'Solve problems on partial derivatives.',
        ),
      ];
      saveAssignments(seedList);
    }
  }

  Future<void> saveAssignments(List<Assignment> list) async {
    state = list;
    final mapList = list.map((a) => a.toMap()).toList();
    await HiveService.saveList(HiveService.assignmentBox, mapList);
  }

  Future<void> addAssignment(Assignment assignment) async {
    final updated = [...state, assignment];
    await saveAssignments(updated);
  }

  Future<void> toggleAssignment(String id) async {
    final updated = state.map((a) {
      if (a.id == id) {
        return a.copyWith(isCompleted: !a.isCompleted);
      }
      return a;
    }).toList();
    await saveAssignments(updated);
  }

  Future<void> deleteAssignment(String id) async {
    final updated = state.where((a) => a.id != id).toList();
    await saveAssignments(updated);
  }

  // Parse custom text using OCR service, add to state
  Future<Assignment> parseTextAndAdd(String text) async {
    final result = await OcrService.parseText(text);
    final assignment = Assignment(
      id: const Uuid().v4(),
      title: result.title,
      courseName: result.courseName,
      dueDate: result.dueDate,
      weightage: result.weightage,
      submissionPlatform: result.submissionPlatform,
      isCompleted: false,
      effortScore: result.effortScore,
      impactScore: result.impactScore,
      description: result.description,
    );
    await addAssignment(assignment);
    return assignment;
  }

  // Parse simulated image using OCR service, add to state
  Future<Assignment> parseImageTemplateAndAdd(int templateIndex) async {
    final result = await OcrService.parseMockImage(templateIndex);
    final assignment = Assignment(
      id: const Uuid().v4(),
      title: result.title,
      courseName: result.courseName,
      dueDate: result.dueDate,
      weightage: result.weightage,
      submissionPlatform: result.submissionPlatform,
      isCompleted: false,
      effortScore: result.effortScore,
      impactScore: result.impactScore,
      description: result.description,
    );
    await addAssignment(assignment);
    return assignment;
  }

  // Predict workload spikes: Returns spike notification if multiple tasks due in a short window
  String? getWorkloadSpikeWarning() {
    final activeTasks = state.where((a) => !a.isCompleted).toList();
    if (activeTasks.length < 3) return null;

    // Check if 3 or more tasks due within a 4-day window
    for (int i = 0; i < activeTasks.length; i++) {
      final baseDate = activeTasks[i].dueDate;
      int count = 0;
      List<String> spikes = [];
      for (final t in activeTasks) {
        final diff = t.dueDate.difference(baseDate).inDays.abs();
        if (diff <= 3) {
          count++;
          spikes.add(t.courseName);
        }
      }
      if (count >= 3) {
        return "Workload spike: ${spikes.toSet().join(', ')} assignments are colliding. Start early to prevent burnout.";
      }
    }
    return null;
  }
}
