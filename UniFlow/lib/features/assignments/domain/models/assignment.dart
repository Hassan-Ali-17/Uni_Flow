class Assignment {
  final String id;
  final String title;
  final String courseName;
  final DateTime dueDate;
  final double weightage; // e.g. 15.0 for 15%
  final String submissionPlatform; // "LMS", "Email", "Portal"
  final bool isCompleted;
  final int effortScore; // 1-5
  final int impactScore; // 1-5
  final String description;

  const Assignment({
    required this.id,
    required this.title,
    required this.courseName,
    required this.dueDate,
    required this.weightage,
    required this.submissionPlatform,
    required this.isCompleted,
    required this.effortScore,
    required this.impactScore,
    this.description = '',
  });

  // Urgency Score calculation: 1 to 5 based on remaining time
  int get urgencyScore {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    if (difference.isNegative || difference.inMinutes <= 0) return 0;
    if (difference.inHours <= 12) return 5;
    if (difference.inDays <= 1) return 4;
    if (difference.inDays <= 3) return 3;
    if (difference.inDays <= 7) return 2;
    return 1;
  }

  // Double priority score from 0.0 to 10.0 based on:
  // - Urgency (40%)
  // - Weightage (30%)
  // - Impact Score (30%)
  double get priorityScore {
    double urgencyPct = urgencyScore / 5.0; // 0.0 to 1.0
    double weightagePct = (weightage.clamp(0.0, 30.0)) / 30.0; // clamp weight to max 30% for scoring
    double impactPct = impactScore / 5.0; // 0.0 to 1.0

    return (urgencyPct * 4.0) + (weightagePct * 3.0) + (impactPct * 3.0);
  }

  Assignment copyWith({
    String? id,
    String? title,
    String? courseName,
    DateTime? dueDate,
    double? weightage,
    String? submissionPlatform,
    bool? isCompleted,
    int? effortScore,
    int? impactScore,
    String? description,
  }) {
    return Assignment(
      id: id ?? this.id,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      dueDate: dueDate ?? this.dueDate,
      weightage: weightage ?? this.weightage,
      submissionPlatform: submissionPlatform ?? this.submissionPlatform,
      isCompleted: isCompleted ?? this.isCompleted,
      effortScore: effortScore ?? this.effortScore,
      impactScore: impactScore ?? this.impactScore,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'courseName': courseName,
      'dueDate': dueDate.toIso8601String(),
      'weightage': weightage,
      'submissionPlatform': submissionPlatform,
      'isCompleted': isCompleted ? 1 : 0,
      'effortScore': effortScore,
      'impactScore': impactScore,
      'description': description,
    };
  }

  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      courseName: map['courseName'] ?? '',
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : DateTime.now(),
      weightage: (map['weightage'] ?? 0.0).toDouble(),
      submissionPlatform: map['submissionPlatform'] ?? 'LMS',
      isCompleted: (map['isCompleted'] ?? 0) == 1,
      effortScore: map['effortScore'] ?? 3,
      impactScore: map['impactScore'] ?? 3,
      description: map['description'] ?? '',
    );
  }
}
