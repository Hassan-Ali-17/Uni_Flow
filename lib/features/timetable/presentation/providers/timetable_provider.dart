import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/models/class_session.dart';

final timetableProvider = StateNotifierProvider<TimetableNotifier, List<ClassSession>>((ref) {
  return TimetableNotifier();
});

class TimetableNotifier extends StateNotifier<List<ClassSession>> {
  TimetableNotifier() : super([]) {
    loadSessions();
  }

  // Load from Hive or seed default courses
  void loadSessions() {
    final list = HiveService.getList(HiveService.timetableBox);
    if (list.isNotEmpty) {
      state = list.map((m) => ClassSession.fromMap(m)).toList();
    } else {
      // Seed default weekly classes
      final seedList = [
        const ClassSession(
          id: 'class_oop_mon',
          courseCode: 'CS-301',
          courseName: 'OOP',
          instructor: 'Dr. Dr. Sarah K.',
          location: 'Seminar Hall 2',
          dayOfWeek: 1, // Monday
          startTime: '09:00',
          endTime: '10:30',
        ),
        const ClassSession(
          id: 'class_oop_wed',
          courseCode: 'CS-301',
          courseName: 'OOP',
          instructor: 'Dr. Dr. Sarah K.',
          location: 'Seminar Hall 2',
          dayOfWeek: 3, // Wednesday
          startTime: '09:00',
          endTime: '10:30',
        ),
        const ClassSession(
          id: 'class_dsa_tue',
          courseCode: 'CS-302',
          courseName: 'Data Structures',
          instructor: 'Prof. Alvi',
          location: 'Lab 3',
          dayOfWeek: 2, // Tuesday
          startTime: '11:00',
          endTime: '12:30',
        ),
        const ClassSession(
          id: 'class_dsa_thu',
          courseCode: 'CS-302',
          courseName: 'Data Structures',
          instructor: 'Prof. Alvi',
          location: 'Lab 3',
          dayOfWeek: 4, // Thursday
          startTime: '11:00',
          endTime: '12:30',
        ),
        const ClassSession(
          id: 'class_dbms_mon',
          courseCode: 'CS-304',
          courseName: 'Database Systems',
          instructor: 'Dr. Faiz',
          location: 'Room 402',
          dayOfWeek: 1, // Monday
          startTime: '13:00',
          endTime: '14:30',
        ),
        const ClassSession(
          id: 'class_dbms_wed',
          courseCode: 'CS-304',
          courseName: 'Database Systems',
          instructor: 'Dr. Faiz',
          location: 'Room 402',
          dayOfWeek: 3, // Wednesday
          startTime: '13:00',
          endTime: '14:30',
        ),
        const ClassSession(
          id: 'class_calc_fri',
          courseCode: 'MT-201',
          courseName: 'Calculus III',
          instructor: 'Prof. Kausar',
          location: 'Auditorium B',
          dayOfWeek: 5, // Friday
          startTime: '10:00',
          endTime: '11:30',
        ),
      ];
      saveSessions(seedList);
    }
  }

  Future<void> saveSessions(List<ClassSession> list) async {
    state = list;
    final mapList = list.map((s) => s.toMap()).toList();
    await HiveService.saveList(HiveService.timetableBox, mapList);
  }

  // Add class with overlap check
  Future<String?> addSession(ClassSession session) async {
    final overlapCourse = checkOverlap(session);
    if (overlapCourse != null) {
      return "Timetable conflict with $overlapCourse on ${getDayName(session.dayOfWeek)} at ${session.startTime}";
    }

    final updated = [...state, session];
    await saveSessions(updated);
    return null;
  }

  Future<void> deleteSession(String id) async {
    final updated = state.where((s) => s.id != id).toList();
    await saveSessions(updated);
  }

  // Returns name of the course if there is an overlap, null otherwise
  String? checkOverlap(ClassSession newSession) {
    final newStart = _timeToMinutes(newSession.startTime);
    final newEnd = _timeToMinutes(newSession.endTime);

    for (final session in state) {
      if (session.dayOfWeek == newSession.dayOfWeek) {
        final existingStart = _timeToMinutes(session.startTime);
        final existingEnd = _timeToMinutes(session.endTime);

        // Overlap condition: startA < endB and endA > startB
        if (newStart < existingEnd && newEnd > existingStart) {
          return session.courseName;
        }
      }
    }
    return null;
  }

  int _timeToMinutes(String timeStr) {
    try {
      final parts = timeStr.split(':');
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return hours * 60 + minutes;
    } catch (_) {
      return 0;
    }
  }

  String getDayName(int day) {
    switch (day) {
      case 1: return "Monday";
      case 2: return "Tuesday";
      case 3: return "Wednesday";
      case 4: return "Thursday";
      case 5: return "Friday";
      case 6: return "Saturday";
      case 7: return "Sunday";
      default: return "";
    }
  }
}
