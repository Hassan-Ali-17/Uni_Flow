import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../widgets/glowing_button.dart';
import '../providers/auth_provider.dart';
import '../../domain/models/user_model.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Form selections
  String _name = 'Hassan';
  String _university = 'Apex Tech University';
  int _semester = 4;
  double _targetGpa = 3.8;

  final List<String> _universities = [
    'Apex Tech University',
    'Stanford University',
    'MIT',
    'NUST',
    'FAST-NUCES',
    'COMSATS',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    final newUser = UserModel(
      id: 'student_custom',
      name: _name,
      email: '${_name.toLowerCase().replaceAll(' ', '')}@uniflow.edu',
      university: _university,
      currentSemester: _semester,
      targetGpa: _targetGpa,
      studyStreak: 1,
      productivityScore: 75,
    );
    ref.read(authProvider.notifier).saveUser(newUser);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.spaceBackground,
        ),
        child: Stack(
          children: [
            // Page view flow
            PageView(
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentPage = page),
              children: [
                _buildWelcomePage(),
                _buildSetupPage(),
                _buildGpaPage(),
              ],
            ),
            // Bottom Action buttons
            Positioned(
              left: 20,
              right: 20,
              bottom: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Page Indicators
                  Row(
                    children: List.generate(3, (idx) {
                      final active = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? AppColors.electricBlue : AppColors.textMuted,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  // Next button
                  GlowingButton(
                    width: 140,
                    text: _currentPage == 2 ? 'Launch OS' : 'Continue',
                    glowColor: AppColors.electricBlue,
                    onTap: _nextPage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'UNIFLOW',
              style: AppTypography.displayLarge.copyWith(fontSize: 40),
            ),
            const SizedBox(height: 8),
            Container(
              height: 2,
              width: 80,
              color: AppColors.cyberCyan,
            ),
            const SizedBox(height: 32),
            Text(
              'A calm, intelligent academic operating system.',
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Eliminate academic chaos, predict GPAs, track attendance, and automate workloads using invisible AI helpers.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: GlassCard(
          borderColor: Colors.white.withOpacity(0.08),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Academic Profile', style: AppTypography.titleLarge),
              const SizedBox(height: 24),
              const Text('Full Name', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              TextFormField(
                initialValue: _name,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  fillColor: Colors.white.withOpacity(0.04),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: AppRadii.radiusMd, borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (val) => _name = val,
              ),
              const SizedBox(height: 16),
              const Text('University', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _university,
                dropdownColor: AppColors.backgroundGradEnd,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  fillColor: Colors.white.withOpacity(0.04),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: AppRadii.radiusMd, borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _universities.map((uni) {
                  return DropdownMenuItem(value: uni, child: Text(uni));
                }).toList(),
                onChanged: (val) => setState(() => _university = val ?? _university),
              ),
              const SizedBox(height: 16),
              const Text('Current Semester', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(8, (idx) {
                  final semNum = idx + 1;
                  final active = semNum == _semester;
                  return InkWell(
                    onTap: () => setState(() => _semester = semNum),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? AppColors.electricBlue : Colors.white.withOpacity(0.04),
                      ),
                      child: Center(
                        child: Text(
                          semNum.toString(),
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGpaPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: GlassCard(
          borderColor: Colors.white.withOpacity(0.08),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GPA Target', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              const Text(
                'Establishing a target helps UniFlow predict grade probabilities and warn you before milestones drop.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  _targetGpa.toStringAsFixed(2),
                  style: AppTypography.statsText.copyWith(
                    fontSize: 48,
                    color: AppColors.cyberCyan,
                    shadows: [
                      BoxShadow(
                        color: AppColors.cyberCyan.withOpacity(0.3),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.cyberCyan,
                  inactiveTrackColor: Colors.white.withOpacity(0.08),
                  thumbColor: AppColors.cyberCyan,
                  overlayColor: AppColors.cyberCyan.withOpacity(0.12),
                ),
                child: Slider(
                  value: _targetGpa,
                  min: 2.0,
                  max: 4.0,
                  divisions: 20,
                  onChanged: (val) => setState(() => _targetGpa = val),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
