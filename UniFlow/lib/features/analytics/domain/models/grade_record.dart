class GradeRecord {
  final String id;
  final String courseCode;
  final String courseName;
  final int credits;
  final String grade; // "A", "B+", etc.
  final double marksScored; // out of 100, optional/predicted
  final String targetGrade; // "A", "A-", etc.

  const GradeRecord({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.grade,
    this.marksScored = 0.0,
    this.targetGrade = 'A',
  });

  double get gpaPoints {
    return gradeToPoints(grade);
  }

  double get targetGpaPoints {
    return gradeToPoints(targetGrade);
  }

  static double gradeToPoints(String gradeLetter) {
    switch (gradeLetter.toUpperCase()) {
      case 'A+':
      case 'A':
        return 4.0;
      case 'A-':
        return 3.7;
      case 'B+':
        return 3.3;
      case 'B':
        return 3.0;
      case 'B-':
        return 2.7;
      case 'C+':
        return 2.3;
      case 'C':
        return 2.0;
      case 'C-':
        return 1.7;
      case 'D+':
        return 1.3;
      case 'D':
        return 1.0;
      case 'F':
      default:
        return 0.0;
    }
  }

  static String pointsToGrade(double points) {
    if (points >= 4.0) return 'A';
    if (points >= 3.7) return 'A-';
    if (points >= 3.3) return 'B+';
    if (points >= 3.0) return 'B';
    if (points >= 2.7) return 'B-';
    if (points >= 2.3) return 'C+';
    if (points >= 2.0) return 'C';
    if (points >= 1.7) return 'C-';
    if (points >= 1.3) return 'D+';
    if (points >= 1.0) return 'D';
    return 'F';
  }

  GradeRecord copyWith({
    String? id,
    String? courseCode,
    String? courseName,
    int? credits,
    String? grade,
    double? marksScored,
    String? targetGrade,
  }) {
    return GradeRecord(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      grade: grade ?? this.grade,
      marksScored: marksScored ?? this.marksScored,
      targetGrade: targetGrade ?? this.targetGrade,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'grade': grade,
      'marksScored': marksScored,
      'targetGrade': targetGrade,
    };
  }

  factory GradeRecord.fromMap(Map<String, dynamic> map) {
    return GradeRecord(
      id: map['id'] ?? '',
      courseCode: map['courseCode'] ?? '',
      courseName: map['courseName'] ?? '',
      credits: map['credits'] ?? 3,
      grade: map['grade'] ?? 'A',
      marksScored: (map['marksScored'] ?? 0.0).toDouble(),
      targetGrade: map['targetGrade'] ?? 'A',
    );
  }
}
