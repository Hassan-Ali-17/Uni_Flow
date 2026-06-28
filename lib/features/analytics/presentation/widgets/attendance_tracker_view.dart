import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../../attendance/domain/models/course_attendance.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';

class AttendanceTrackerView extends ConsumerStatefulWidget {
  const AttendanceTrackerView({super.key});

  @override
  ConsumerState<AttendanceTrackerView> createState() => _AttendanceTrackerViewState();
}

class _AttendanceTrackerViewState extends ConsumerState<AttendanceTrackerView> {
  // Map containing course IDs and their active simulated bunks
  final Map<String, int> _simulatedBunks = {};

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(attendanceProvider);
    final notifier = ref.read(attendanceProvider.notifier);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      itemBuilder: (context, idx) {
        final c = courses[idx];
        final simBunks = _simulatedBunks[c.id] ?? 0;
        
        // Projected stats
        final projectedTotal = c.totalClasses + simBunks;
        final double projectedPct = projectedTotal == 0 
            ? 100.0 
            : (c.attendedClasses / projectedTotal) * 100.0;
        final isProjectedSafe = projectedPct >= c.minRequiredPercentage;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.courseName, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                        Text('${c.courseCode} • Min: ${c.minRequiredPercentage.toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                    _buildPercentageRing(c.attendancePercentage, c.minRequiredPercentage),
                  ],
                ),
                const SizedBox(height: 16),
                // Increment/Decrement controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Actual Classes:', style: TextStyle(color: Colors.white, fontSize: 13)),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => notifier.decrementAttended(c.id),
                          icon: const Icon(Icons.remove_circle_outline, color: AppColors.textSecondary, size: 20),
                        ),
                        Text('${c.attendedClasses} / ${c.totalClasses}', style: AppTypography.titleMedium),
                        IconButton(
                          onPressed: () => notifier.incrementAttended(c.id),
                          icon: const Icon(Icons.add_circle_outline, color: AppColors.cyberCyan, size: 20),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => notifier.incrementMissed(c.id),
                          child: const Text('Missed', style: TextStyle(color: AppColors.accentMagenta, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(color: Colors.white10),
                const SizedBox(height: 8),
                // Bunk Simulator Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bunk Simulator', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    Text(
                      simBunks == 0 
                          ? 'Projected: ${projectedPct.toStringAsFixed(1)}%' 
                          : 'Bunking $simBunks: ${projectedPct.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isProjectedSafe ? AppColors.cyberCyan : AppColors.danger,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: isProjectedSafe ? AppColors.cyberCyan : AppColors.danger,
                    inactiveTrackColor: Colors.white.withOpacity(0.06),
                    thumbColor: isProjectedSafe ? AppColors.cyberCyan : AppColors.danger,
                    overlayColor: (isProjectedSafe ? AppColors.cyberCyan : AppColors.danger).withOpacity(0.12),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: simBunks.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    onChanged: (val) {
                      setState(() {
                        _simulatedBunks[c.id] = val.toInt();
                      });
                    },
                  ),
                ),
                // Coach assistant text
                _buildSimulationCoach(c, simBunks, projectedPct, isProjectedSafe),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPercentageRing(double pct, double minReq) {
    final Color ringColor = pct >= minReq 
        ? AppColors.cyberCyan 
        : AppColors.danger;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor.withOpacity(0.15), width: 3),
      ),
      child: Center(
        child: Text(
          '${pct.toStringAsFixed(0)}%',
          style: TextStyle(color: ringColor, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSimulationCoach(CourseAttendance c, int simBunks, double projPct, bool isSafe) {
    if (simBunks == 0) {
      if (c.attendancePercentage < c.minRequiredPercentage) {
        return Text(
          '⚠️ Danger: Attend next ${c.classesToAttendToRecover} classes to recover safety margin.',
          style: const TextStyle(color: AppColors.danger, fontSize: 11, fontStyle: FontStyle.italic),
        );
      }
      return Text(
        '✨ Safe: You can safely bunk ${c.safeBunks} more classes.',
        style: const TextStyle(color: AppColors.success, fontSize: 11, fontStyle: FontStyle.italic),
      );
    }

    if (!isSafe) {
      return Text(
        '🚨 Warning: Bunking $simBunks classes drops you below safety threshold!',
        style: const TextStyle(color: AppColors.danger, fontSize: 11, fontWeight: FontWeight.w600),
      );
    }

    return Text(
      '👍 Approved: You will remain safe at ${projPct.toStringAsFixed(1)}%.',
      style: const TextStyle(color: AppColors.success, fontSize: 11),
    );
  }
}
