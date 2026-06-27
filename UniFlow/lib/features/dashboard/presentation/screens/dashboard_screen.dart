import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../timetable/presentation/providers/timetable_provider.dart';
import '../../../assignments/presentation/providers/assignments_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // Adaptive Dashboard Mode: 0 = Morning, 1 = Late Night, 2 = Exam Season
  int _dashboardMode = 0;

  @override
  Widget build(BuildContext context) {
    final student = ref.watch(authProvider);
    final classes = ref.watch(timetableProvider);
    final assignments = ref.watch(assignmentsProvider);
    final attendanceNotifier = ref.watch(attendanceProvider.notifier);

    if (student == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Determine current day of week (1=Mon, 7=Sun)
    final todayWeekday = DateTime.now().weekday;
    final todayClasses = classes.where((c) => c.dayOfWeek == todayWeekday).toList();

    // Warnings & alerts
    final attendanceWarnings = attendanceNotifier.getDangerWarnings();
    final workloadWarning = ref.watch(assignmentsProvider.notifier).getWorkloadSpikeWarning();

    return Scaffold(
      backgroundColor: _getBgColor(),
      body: Container(
        decoration: BoxDecoration(
          gradient: _getBgGradient(),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0, bottom: 120.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(student),
                const SizedBox(height: 16),
                _buildModeSelector(),
                const SizedBox(height: 24),
                _buildStatsRow(student),
                const SizedBox(height: 24),
                _buildAlertsSection(attendanceWarnings, workloadWarning),
                const SizedBox(height: 24),
                if (_dashboardMode == 2) ...[
                  _buildExamsFocus(assignments),
                ] else ...[
                  _buildClassesTimeline(todayClasses),
                  const SizedBox(height: 24),
                  _buildTaskOverview(assignments),
                ],
              ],
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut),
          ),
        ),
      ),
    );
  }

  Color _getBgColor() {
    if (_dashboardMode == 1) return const Color(0xFF040508); // Late night extra dark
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
        colors: [AppColors.backgroundGradStart, Color(0xFF1E0E15)], // Subtle red hue
      );
    }
    return AppGradients.spaceBackground;
  }

  Widget _buildHeader(student) {
    String greeting = "Welcome back";
    if (_dashboardMode == 0) greeting = "Good morning";
    if (_dashboardMode == 1) greeting = "Working late";
    if (_dashboardMode == 2) greeting = "Exam mode active";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              student.name,
              style: AppTypography.displayMedium,
            ),
          ],
        ),
        Text(
          DateFormat('EEEE, MMM d').format(DateTime.now()),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector() {
    return Row(
      children: [
        _buildModeButton(0, "🌅 Morning"),
        const SizedBox(width: 8),
        _buildModeButton(1, "🌃 Late Night"),
        const SizedBox(width: 8),
        _buildModeButton(2, "📝 Exam Season"),
      ],
    );
  }

  Widget _buildModeButton(int modeIndex, String label) {
    final active = _dashboardMode == modeIndex;
    final activeColor = modeIndex == 1 
        ? Colors.amber 
        : modeIndex == 2 
            ? AppColors.accentMagenta 
            : AppColors.cyberCyan;

    return InkWell(
      onTap: () => setState(() => _dashboardMode = modeIndex),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active ? activeColor.withOpacity(0.12) : Colors.white.withOpacity(0.03),
          border: Border.all(
            color: active ? activeColor.withOpacity(0.4) : Colors.transparent,
            width: 1,
          ),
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

  Widget _buildStatsRow(student) {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            borderColor: Colors.white.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.local_fire_department, color: Colors.orange, size: 20),
                    SizedBox(width: 6),
                    Text('Study Streak', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${student.studyStreak}',
                      style: AppTypography.statsText.copyWith(color: Colors.orange),
                    ),
                    const SizedBox(width: 4),
                    const Text('days', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GlassCard(
            borderColor: Colors.white.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt, color: AppColors.cyberCyan, size: 20),
                    const SizedBox(width: 6),
                    const Text('Productivity Score', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${student.productivityScore}',
                      style: AppTypography.statsText.copyWith(color: AppColors.cyberCyan),
                    ),
                    const SizedBox(width: 4),
                    const Text('XP', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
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
                Icon(Icons.warning_amber_rounded, color: AppColors.accentMagenta, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    workloadWarning,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...attendanceWarnings.map((warning) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: GlassCard(
              borderColor: AppColors.danger.withOpacity(0.2),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.danger, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      warning,
                      style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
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

  Widget _buildClassesTimeline(List todayClasses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("TODAY'S TIMELINE", style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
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
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: todayClasses.length,
            itemBuilder: (context, idx) {
              final c = todayClasses[idx];
              final isFirst = idx == 0;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isFirst ? AppColors.cyberCyan : Colors.white.withOpacity(0.2),
                          boxShadow: isFirst
                              ? [BoxShadow(color: AppColors.cyberCyan.withOpacity(0.5), blurRadius: 6)]
                              : [],
                        ),
                      ),
                      if (idx != todayClasses.length - 1)
                        Container(
                          width: 2,
                          height: 70,
                          color: Colors.white.withOpacity(0.08),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Class details
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: GlassCard(
                        borderColor: isFirst ? AppColors.cyberCyan.withOpacity(0.15) : null,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.courseName,
                                  style: AppTypography.titleMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.room_outlined, color: AppColors.textSecondary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(c.location, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.person_outline_sharp, color: AppColors.textSecondary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      c.instructor.split(' ').last,
                                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  c.startTime,
                                  style: AppTypography.statsText.copyWith(fontSize: 16, color: AppColors.textPrimary),
                                ),
                                Text(
                                  c.endTime,
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildTaskOverview(assignments) {
    final pending = assignments.where((a) => !a.isCompleted).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PENDING TASKS', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
            Text('${pending.length} remaining', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 12),
        if (pending.isEmpty)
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
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pending.length.clamp(0, 3), // show top 3
            itemBuilder: (context, idx) {
              final a = pending[idx];
              final urgencyColor = a.urgencyScore >= 4 ? AppColors.danger : AppColors.electricBlue;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: GlassCard(
                  borderColor: a.urgencyScore >= 4 ? AppColors.danger.withOpacity(0.15) : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: AppColors.cardBgSecondary,
                                ),
                                child: Text(
                                  a.courseName,
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${a.weightage.toStringAsFixed(0)}% weight',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Due in ${a.dueDate.difference(DateTime.now()).inDays + 1}d',
                            style: TextStyle(
                              color: urgencyColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            a.submissionPlatform,
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildExamsFocus(assignments) {
    final examTasks = assignments.where((a) => a.weightage >= 15 && !a.isCompleted).toList();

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
              child: Text(
                'No critical upcoming exams. Breathe easy! 🍃',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: examTasks.length,
            itemBuilder: (context, idx) {
              final e = examTasks[idx];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: GlassCard(
                  borderColor: AppColors.accentMagenta.withOpacity(0.2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accentMagenta.withOpacity(0.12),
                          borderRadius: AppRadii.radiusSm,
                        ),
                        child: Text(
                          '${e.dueDate.difference(DateTime.now()).inDays + 1}d left',
                          style: TextStyle(
                            color: AppColors.accentMagenta,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
