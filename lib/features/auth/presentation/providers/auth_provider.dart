import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/hive_service.dart';
import '../../domain/models/user_model.dart';

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  AuthNotifier() : super(null) {
    loadUser();
  }

  // Load user from Hive, or seed a default mock user if empty
  void loadUser() {
    final cached = HiveService.getItem(HiveService.userBox, 'current_student');
    if (cached != null) {
      state = UserModel.fromMap(cached);
    } else {
      // Seed default elite student profile
      final seedUser = const UserModel(
        id: 'student_hassan',
        name: 'Noor ul Hassan',
        email: 'noor@uniflow.edu',
        university: 'Apex Tech University',
        currentSemester: 4,
        targetGpa: 3.8,
        studyStreak: 12,
        productivityScore: 88,
      );
      saveUser(seedUser);
    }
  }

  Future<void> saveUser(UserModel user) async {
    state = user;
    await HiveService.saveItem(HiveService.userBox, 'current_student', user.toMap());
  }

  // Update specific fields
  Future<void> updateProfile({
    String? name,
    String? university,
    double? targetGpa,
    int? currentSemester,
  }) async {
    if (state == null) return;
    final updated = state!.copyWith(
      name: name,
      university: university,
      targetGpa: targetGpa,
      currentSemester: currentSemester,
    );
    await saveUser(updated);
  }

  // Increment streak
  Future<void> incrementStreak() async {
    if (state == null) return;
    final updated = state!.copyWith(
      studyStreak: state!.studyStreak + 1,
      productivityScore: (state!.productivityScore + 2).clamp(0, 100),
    );
    await saveUser(updated);
  }

  // Set productivity score
  Future<void> updateProductivityScore(int score) async {
    if (state == null) return;
    final updated = state!.copyWith(
      productivityScore: score.clamp(0, 100),
    );
    await saveUser(updated);
  }

  // Log out/Reset
  Future<void> logout() async {
    state = null;
    await HiveService.clearBox(HiveService.userBox);
  }
}
