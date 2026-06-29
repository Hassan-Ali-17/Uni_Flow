import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../widgets/glowing_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(authProvider);

    if (student == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildProfileCard(student),
              const SizedBox(height: 24),
              Text('ACHIEVEMENT BADGES', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              _buildBadgesGrid(student),
              const SizedBox(height: 24),
              Text('SYSTEM COMMANDS', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              _buildSettingsList(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Student Operating System', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const SizedBox(height: 4),
        Text('Academic Profile', style: AppTypography.displayMedium),
      ],
    );
  }

  Widget _buildProfileCard(student) {
    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.electricBlue.withOpacity(0.15),
            child: Text(
              student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
              style: AppTypography.displaySmall.copyWith(color: AppColors.electricBlue),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold)),
                Text(student.university, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: AppRadii.radiusXs),
                      child: Text('Sem ${student.currentSemester}', style: const TextStyle(color: AppColors.cyberCyan, fontSize: 11)),
                    ),
                    const SizedBox(width: 8),
                    Text('Target GPA: ${student.targetGpa.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid(student) {
    final hasHighStreak = student.studyStreak >= 10;
    final hasHighGpa = student.targetGpa >= 3.7;

    return Row(
      children: [
        Expanded(
          child: GlassCard(
            borderColor: hasHighStreak ? Colors.orange.withOpacity(0.2) : null,
            child: Column(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: hasHighStreak ? Colors.orange : AppColors.textMuted,
                  size: 28,
                ),
                const SizedBox(height: 8),
                const Text('Consistent Builder', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  hasHighStreak ? '10+ Days Streak' : 'Streak < 10 days',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GlassCard(
            borderColor: hasHighGpa ? AppColors.cyberCyan.withOpacity(0.2) : null,
            child: Column(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: hasHighGpa ? AppColors.cyberCyan : AppColors.textMuted,
                  size: 28,
                ),
                const SizedBox(height: 8),
                const Text('GPA Architect', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  hasHighGpa ? 'A grade Target' : 'B grade Target',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _buildSettingsItem(
          icon: Icons.refresh,
          color: AppColors.cyberCyan,
          title: 'Reseed Demo Data',
          subtitle: 'Refresh Hive database with mock templates',
          onTap: () {
            ref.read(authProvider.notifier).logout();
            ref.read(authProvider.notifier).loadUser();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hive databases successfully reseeded!'), backgroundColor: AppColors.success),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildSettingsItem(
          icon: Icons.power_settings_new,
          color: AppColors.danger,
          title: 'Reset Application',
          subtitle: 'Clear all student data and logout',
          onTap: () {
            ref.read(authProvider.notifier).logout();
            context.go('/auth');
          },
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppColors.textMuted, size: 14),
        ],
      ),
    );
  }
}
