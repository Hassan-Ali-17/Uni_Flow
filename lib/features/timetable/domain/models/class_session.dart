class ClassSession {
  final String id;
  final String courseCode;
  final String courseName;
  final String instructor;
  final String location;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"

  const ClassSession({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.instructor,
    required this.location,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  ClassSession copyWith({
    String? id,
    String? courseCode,
    String? courseName,
    String? instructor,
    String? location,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
  }) {
    return ClassSession(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      instructor: instructor ?? this.instructor,
      location: location ?? this.location,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseCode': courseCode,
      'courseName': courseName,
      'instructor': instructor,
      'location': location,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory ClassSession.fromMap(Map<String, dynamic> map) {
    return ClassSession(
      id: map['id'] ?? '',
      courseCode: map['courseCode'] ?? '',
      courseName: map['courseName'] ?? '',
      instructor: map['instructor'] ?? '',
      location: map['location'] ?? '',
      dayOfWeek: map['dayOfWeek'] ?? 1,
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
    );
  }
}
