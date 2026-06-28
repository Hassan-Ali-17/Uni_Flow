import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../../analytics/presentation/providers/analytics_provider.dart';
import '../../../assignments/domain/models/assignment.dart';
import '../../../assignments/presentation/providers/assignments_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../timetable/domain/models/class_session.dart';
import '../../../timetable/presentation/providers/timetable_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _dashboardMode = 0;

  static const _classColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.electricBlue,
    AppColors.danger,
    AppColors.warning,
  ];

  @override
  Widget build(BuildContext context) {
    final student = ref.watch(authProvider);
    final classes = ref.watch(timetableProvider);
    final assignments = ref.watch(assignmentsProvider);
    final attendance = ref.watch(attendanceProvider);
    final analytics = ref.watch(analyticsProvider.notifier);
    final attendanceNotifier = ref.watch(attendanceProvider.notifier);
    final assignmentsNotifier = ref.watch(assignmentsProvider.notifier);

    if (student == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final todayWeekday = DateTime.now().weekday;
    final todayClasses = classes.where((c) => c.dayOfWeek == todayWeekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final pending = assignments.where((a) => !a.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final dueToday = pending.where((a) => _isDueToday(a.dueDate)).length;
    final minSafeBunks = attendance.isEmpty
        ? 0
        : attendance.map((a) => a.safeBunks).reduce((a, b) => a < b ? a : b);
    final avgAttendance = attendance.isEmpty
        ? 100.0
        : attendance.map((a) => a.attendancePercentage).reduce((a, b) => a + b) / attendance.length;
    final gpa = analytics.currentSemesterGpa;
    final attendanceWarnings = attendanceNotifier.getDangerWarnings();
    final workloadWarning = assignmentsNotifier.getWorkloadSpikeWarning();

    return Scaffold(
      backgroundColor: _getBgColor(),
      body: Container(
        decoration: BoxDecoration(gradient: _getBgGradient()),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(student),
                const SizedBox(height: 20),
                _buildStreakCard(student, avgAttendance),
                const SizedBox(height: 16),
                _buildModeSelector(),
                const SizedBox(height: 20),
                _buildStatsRow(gpa, dueToday, minSafeBunks),
                const SizedBox(height: 20),
                _buildAlertsSection(attendanceWarnings, workloadWarning),
                if (attendanceWarnings.isNotEmpty || workloadWarning != null)
                  const SizedBox(height: 20),
                if (_dashboardMode == 2) ...[
                  _buildExamsFocus(pending),
                ] else ...[
                  _buildTodayClasses(todayClasses),
                  const SizedBox(height: 20),
                  _buildUpcomingAssignments(pending),
                ],
              ],
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut),
          ),
        ),
      ),
    );
  }

  bool _isDueToday(DateTime due) {
    final now = DateTime.now();
    return due.year == now.year && due.month == now.month && due.day == now.day;
  }

  Color _getBgColor() {
    if (_dashboardMode == 1) return const Color(0xFF040508);
    return AppColors.background;
  }

  LinearGradient _getBgGradient() {
    if (_dashboardMode == 1) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF040508), Color(0xFF080B12)],
      );
    }
    if (_dashboardMode == 2) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.backgroundGradStart, Color(0xFF1E0E15)],
      );
    }
    return AppGradients.spaceBackground;
  }

  Widget _buildHeader(UserModel student) {
    final greeting = switch (_dashboardMode) {
      0 => 'Good morning,',
      1 => 'Working late,',
      _ => 'Exam mode —',
    };
    final initial = student.name.isNotEmpty ? student.name[0].toUpperCase() : '?';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              Text(
                '${student.name} 👋',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Center(
            child: Text(initial, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _buildStreakCard(UserModel student, double avgAttendance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.3),
            AppColors.secondary.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${student.studyStreak} Day Streak',
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  student.studyStreak >= 7 ? "Keep it up! You're on fire." : 'Build momentum — show up today.',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${avgAttendance.toStringAsFixed(0)}%',
                style: AppTypography.statsText.copyWith(color: AppColors.secondary, fontSize: 22),
              ),
              const Text('Attendance', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    return Row(
      children: [
        _buildModeButton(0, '🌅 Morning'),
        const SizedBox(width: 8),
        _buildModeButton(1, '🌃 Late Night'),
        const SizedBox(width: 8),
        _buildModeButton(2, '📝 Exam Season'),
      ],
    );
  }

  Widget _buildModeButton(int modeIndex, String label) {
    final active = _dashboardMode == modeIndex;
    final activeColor = switch (modeIndex) {
      1 => AppColors.warning,
      2 => AppColors.accentMagenta,
      _ => AppColors.secondary,
    };

    return InkWell(
      onTap: () => setState(() => _dashboardMode = modeIndex),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active ? activeColor.withOpacity(0.12) : Colors.white.withOpacity(0.03),
          border: Border.all(color: active ? activeColor.withOpacity(0.4) : Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: active ? activeColor : AppColors.textSecondary,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(double gpa, int dueToday, int safeBunks) {
    return Row(
      children: [
        _buildStatCard(
          gpa > 0 ? gpa.toStringAsFixed(1) : '—',
          'Current GPA',
          Icons.school_outlined,
          AppColors.primary,
        ),
        const SizedBox(width: 12),
        _buildStatCard('$dueToday', 'Due Today', Icons.assignment_outlined, AppColors.warning),
        const SizedBox(width: 12),
        _buildStatCard('$safeBunks', 'Safe Bunks', Icons.event_busy_outlined, AppColors.secondary),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: AppTypography.statsText.copyWith(fontSize: 20, color: AppColors.textPrimary)),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsSection(List<String> attendanceWarnings, String? workloadWarning) {
    final hasAlert = attendanceWarnings.isNotEmpty || workloadWarning != null;
    if (!hasAlert) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('INBOX ALERTS', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        if (workloadWarning != null) ...[
          GlassCard(
            borderColor: AppColors.accentMagenta.withOpacity(0.3),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.accentMagenta, size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text(workloadWarning, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3))),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...attendanceWarnings.map((warning) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                borderColor: AppColors.danger.withOpacity(0.2),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.danger, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text(warning, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3))),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildTodayClasses(List<ClassSession> todayClasses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Today's Classes", style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        if (todayClasses.isEmpty)
          const GlassCard(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Center(
              child: Text(
                'No classes scheduled today. Time for deep work! ✨',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ...todayClasses.asMap().entries.map((entry) {
            final color = _classColors[entry.key % _classColors.length];
            final c = entry.value;
            return _buildClassTile(c.startTime, c.courseName, c.location, color);
          }),
      ],
    );
  }

  Widget _buildClassTile(String time, String subject, String room, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Text(time, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(subject, style: AppTypography.titleMedium.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(room, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingAssignments(List<Assignment> pending) {
    final top = pending.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Upcoming Assignments', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            if (pending.isNotEmpty)
              Text('${pending.length} remaining', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 12),
        if (top.isEmpty)
          const GlassCard(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Center(
              child: Text(
                'No pending assignments ✨\nYour future self is proud.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, height: 1.4),
              ),
            ),
          )
        else
          ...top.map((a) => _buildAssignmentTile(a)),
      ],
    );
  }

  Widget _buildAssignmentTile(Assignment a) {
    final urgent = a.urgencyScore >= 4 || _isDueToday(a.dueDate);
    final daysLeft = a.dueDate.difference(DateTime.now()).inDays;
    final dueLabel = daysLeft <= 0
        ? 'Today'
        : daysLeft == 1
            ? 'Tomorrow'
            : 'In $daysLeft days';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: urgent ? AppColors.danger : AppColors.secondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title, style: AppTypography.titleMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(a.courseName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Text(
            dueLabel,
            style: TextStyle(
              color: urgent ? AppColors.danger : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamsFocus(List<Assignment> pending) {
    final examTasks = pending.where((a) => a.weightage >= 15).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CRITICAL HIGH-WEIGHT CHECKS',
          style: AppTypography.titleMedium.copyWith(color: AppColors.accentMagenta, fontSize: 13),
        ),
        const SizedBox(height: 12),
        if (examTasks.isEmpty)
          const GlassCard(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Center(
              child: Text('No critical upcoming exams. Breathe easy! 🍃', style: TextStyle(color: AppColors.textSecondary)),
            ),
          )
        else
          ...examTasks.map((e) {
            final daysLeft = e.dueDate.difference(DateTime.now()).inDays + 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                borderColor: AppColors.accentMagenta.withOpacity(0.2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            '${e.courseName} • Weight: ${e.weightage.toStringAsFixed(0)}%',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentMagenta.withOpacity(0.12),
                        borderRadius: AppRadii.radiusSm,
                      ),
                      child: Text(
                        '${daysLeft}d left',
                        style: const TextStyle(color: AppColors.accentMagenta, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
