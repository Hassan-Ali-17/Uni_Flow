class UserModel {
  final String id;
  final String name;
  final String email;
  final String university;
  final int currentSemester;
  final double targetGpa;
  final int studyStreak;
  final int productivityScore;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.university,
    required this.currentSemester,
    required this.targetGpa,
    required this.studyStreak,
    required this.productivityScore,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? university,
    int? currentSemester,
    double? targetGpa,
    int? studyStreak,
    int? productivityScore,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      university: university ?? this.university,
      currentSemester: currentSemester ?? this.currentSemester,
      targetGpa: targetGpa ?? this.targetGpa,
      studyStreak: studyStreak ?? this.studyStreak,
      productivityScore: productivityScore ?? this.productivityScore,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'university': university,
      'currentSemester': currentSemester,
      'targetGpa': targetGpa,
      'studyStreak': studyStreak,
      'productivityScore': productivityScore,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      university: map['university'] ?? '',
      currentSemester: map['currentSemester'] ?? 1,
      targetGpa: (map['targetGpa'] ?? 0.0).toDouble(),
      studyStreak: map['studyStreak'] ?? 0,
      productivityScore: map['productivityScore'] ?? 0,
    );
  }
}
