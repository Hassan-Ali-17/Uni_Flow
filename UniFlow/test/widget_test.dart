import 'package:flutter_test/flutter_test.dart';
import 'package:uniflow/features/assignments/domain/models/assignment.dart';
import 'package:uniflow/features/attendance/domain/models/course_attendance.dart';

void main() {
  group('UniFlow Domain Model Tests', () {
    test('Assignment priority score calculation', () {
      final now = DateTime.now();
      final urgentTask = Assignment(
        id: '1',
        title: 'OOP Quiz 2',
        courseName: 'OOP',
        dueDate: now.add(const Duration(hours: 4)), // High Urgency
        weightage: 15.0, // High weight
        submissionPlatform: 'LMS',
        isCompleted: false,
        effortScore: 2,
        impactScore: 4,
      );

      final calmTask = Assignment(
        id: '2',
        title: 'Optional Reading',
        courseName: 'Calc',
        dueDate: now.add(const Duration(days: 12)), // Low Urgency
        weightage: 2.0, // Low weight
        submissionPlatform: 'LMS',
        isCompleted: false,
        effortScore: 1,
        impactScore: 1,
      );

      expect(urgentTask.urgencyScore, equals(5));
      expect(calmTask.urgencyScore, equals(1));
      expect(urgentTask.priorityScore > calmTask.priorityScore, isTrue);
    });

    test('Attendance bunk simulator projections', () {
      const attendance = CourseAttendance(
        id: 'att_oop',
        courseCode: 'CS-301',
        courseName: 'OOP',
        attendedClasses: 12,
        totalClasses: 15,
        minRequiredPercentage: 75.0,
      );

      // Percentage is (12/15) * 100 = 80%
      expect(attendance.attendancePercentage, equals(80.0));
      // Bunks allowed before dropping below 75%:
      // (12/16) * 100 = 75% -> 1 bunk allowed
      expect(attendance.safeBunks, equals(1));
    });
  });
}
