import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_animations.dart';
import '../widgets/attendance_tracker_view.dart';
import '../widgets/gpa_predictor_view.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _activeTab = 0; // 0 = GPA Predictor, 1 = Attendance Tracker

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildTabSelector(),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: AppAnimations.quick,
                    child: _activeTab == 0 
                        ? const GpaPredictorView() 
                        : const AttendanceTrackerView(),
                  ),
                ),
              ),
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
        Text('Academic Analytics', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const SizedBox(height: 4),
        Text('Performance', style: AppTypography.displayMedium),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(0, '📊 GPA Predictor'),
          ),
          Expanded(
            child: _buildTabButton(1, '✅ Attendance'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int tabIndex, String label) {
    final active = _activeTab == tabIndex;
    final activeColor = tabIndex == 0 ? AppColors.electricBlue : AppColors.cyberCyan;

    return InkWell(
      onTap: () => setState(() => _activeTab = tabIndex),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: AppAnimations.quick,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: active ? activeColor.withOpacity(0.12) : Colors.transparent,
          border: Border.all(
            color: active ? activeColor.withOpacity(0.3) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? activeColor : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
