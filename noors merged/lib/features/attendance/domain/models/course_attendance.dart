import 'dart:math';

class CourseAttendance {
  final String id;
  final String courseCode;
  final String courseName;
  final int attendedClasses;
  final int totalClasses;
  final double minRequiredPercentage; // Default is usually 75.0

  const CourseAttendance({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.attendedClasses,
    required this.totalClasses,
    this.minRequiredPercentage = 75.0,
  });

  double get attendancePercentage {
    if (totalClasses == 0) return 100.0;
    return (attendedClasses / totalClasses) * 100.0;
  }

  // Bunks they can take before falling below minimum requirement
  int get safeBunks {
    if (attendancePercentage < minRequiredPercentage) return 0;
    // Calculation: (attendedClasses / (totalClasses + x)) * 100 >= minRequiredPercentage
    // x <= (attendedClasses * 100 / minRequiredPercentage) - totalClasses
    double maxTotal = (attendedClasses * 100.0) / minRequiredPercentage;
    int possibleBunks = (maxTotal - totalClasses).floor();
    return max(0, possibleBunks);
  }

  // How many consecutive classes they must attend to reach the minimum percentage
  int get classesToAttendToRecover {
    if (attendancePercentage >= minRequiredPercentage) return 0;
    // (attendedClasses + y) / (totalClasses + y) >= R / 100
    // y * (1 - R/100) >= (R/100 * totalClasses) - attendedClasses
    double r = minRequiredPercentage / 100.0;
    double numerator = (r * totalClasses) - attendedClasses;
    double denominator = 1.0 - r;
    if (denominator <= 0) return 0;
    return (numerator / denominator).ceil();
  }

  CourseAttendance copyWith({
    String? id,
    String? courseCode,
    String? courseName,
    int? attendedClasses,
    int? totalClasses,
    double? minRequiredPercentage,
  }) {
    return CourseAttendance(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      attendedClasses: attendedClasses ?? this.attendedClasses,
      totalClasses: totalClasses ?? this.totalClasses,
      minRequiredPercentage: minRequiredPercentage ?? this.minRequiredPercentage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseCode': courseCode,
      'courseName': courseName,
      'attendedClasses': attendedClasses,
      'totalClasses': totalClasses,
      'minRequiredPercentage': minRequiredPercentage,
    };
  }

  factory CourseAttendance.fromMap(Map<String, dynamic> map) {
    return CourseAttendance(
      id: map['id'] ?? '',
      courseCode: map['courseCode'] ?? '',
      courseName: map['courseName'] ?? '',
      attendedClasses: map['attendedClasses'] ?? 0,
      totalClasses: map['totalClasses'] ?? 0,
      minRequiredPercentage: (map['minRequiredPercentage'] ?? 75.0).toDouble(),
    );
  }
}
