import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../widgets/glowing_button.dart';
import '../../../../widgets/scan_animation.dart';
import '../../domain/models/assignment.dart';
import '../providers/assignments_provider.dart';

class AssignmentsScreen extends ConsumerStatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  ConsumerState<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends ConsumerState<AssignmentsScreen> {
  int _selectedFilter = 1; // 0 = All, 1 = Pending, 2 = Completed
  bool _isParsing = false;

  void _showParserSheet() {
    final textCtrl = TextEditingController(
      text: "Guys, Quiz 2 tomorrow for OOP. 15% weightage. Upload on LMS by 11:00 PM. No extensions!",
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundGradEnd,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('AI Parser Console', style: AppTypography.displayMedium.copyWith(fontSize: 18)),
                  const SizedBox(height: 12),
                  const Text(
                    'Paste WhatsApp announcements, LMS notices, or syllabus clips. Our AI engine extracts parameters instantly.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: textCtrl,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      fillColor: Colors.white.withOpacity(0.04),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: AppRadii.radiusMd, borderSide: BorderSide.none),
                      hintText: 'Enter text alert...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Mock templates helper
                  const Text('Sample Templates:', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildTemplateChip(setSheetState, textCtrl, 0, 'WhatsApp OOP'),
                      const SizedBox(width: 8),
                      _buildTemplateChip(setSheetState, textCtrl, 1, 'DSA Syllabus'),
                      const SizedBox(width: 8),
                      _buildTemplateChip(setSheetState, textCtrl, 2, 'LMS SQL'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_isParsing)
                    const Column(
                      children: [
                        CircularProgressIndicator(color: AppColors.purpleNeon),
                        SizedBox(height: 12),
                        Text('Analyzing text context, calculating priorities...', style: TextStyle(color: AppColors.purpleNeon, fontSize: 12)),
                      ],
                    )
                  else
                    GlowingButton(
                      text: 'Execute AI Parsing',
                      glowColor: AppColors.purpleNeon,
                      gradient: const LinearGradient(colors: [AppColors.purpleNeon, AppColors.accentMagenta]),
                      onTap: () async {
                        setSheetState(() => _isParsing = true);
                        Navigator.pop(context); // close sheet
                        
                        // Parse in main notifier
                        final loadedTask = await ref.read(assignmentsProvider.notifier).parseTextAndAdd(textCtrl.text);
                        
                        setState(() => _isParsing = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("AI extracted: '${loadedTask.title}' (Priority score: ${loadedTask.priorityScore.toStringAsFixed(1)})"),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTemplateChip(void Function(void Function()) setSheetState, TextEditingController ctrl, int index, String label) {
    return InkWell(
      onTap: () {
        setSheetState(() {
          if (index == 0) {
            ctrl.text = "Guys, Quiz 2 tomorrow for OOP. 15% weightage. Covers Chapters 4 & 5. Upload on LMS by 11 PM.";
          } else if (index == 1) {
            ctrl.text = "Data Structures (CS-302)\nGrade Distribution:\n- Assignments: 20%\nNote: Stack & Queue Implementation due in 4 days.";
          } else {
            ctrl.text = "Database Systems (CS-304)\nAssignment 3 - SQL Optimization has been posted. Submission platform: Student Portal. Deadline: July 10, Weightage: 10%.";
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: AppRadii.radiusSm),
        child: Text(label, style: const TextStyle(color: AppColors.cyberCyan, fontSize: 11)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignments = ref.watch(assignmentsProvider);
    
    // Filtering logic
    List<Assignment> filtered = assignments;
    if (_selectedFilter == 1) {
      filtered = assignments.where((a) => !a.isCompleted).toList();
    } else if (_selectedFilter == 2) {
      filtered = assignments.where((a) => a.isCompleted).toList();
    }

    // Sort: uncompleted first, then by priority score descending
    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return b.priorityScore.compareTo(a.priorityScore);
    });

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
              _buildFilterTabs(),
              const SizedBox(height: 24),
              Expanded(
                child: _buildTasksList(filtered),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Intelligent Command', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 4),
            Text('Academic Tasks', style: AppTypography.displayMedium),
          ],
        ),
        IconButton(
          onPressed: _showParserSheet,
          icon: const Icon(Icons.psychology_outlined, color: AppColors.purpleNeon, size: 30),
          tooltip: 'AI Announcement Parser',
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['All', 'Pending', 'Completed'];
    return Row(
      children: List.generate(3, (idx) {
        final active = idx == _selectedFilter;
        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: InkWell(
            onTap: () => setState(() => _selectedFilter = idx),
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: AppAnimations.quick,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: active ? AppColors.purpleNeon.withOpacity(0.12) : Colors.white.withOpacity(0.03),
                border: Border.all(
                  color: active ? AppColors.purpleNeon.withOpacity(0.4) : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Text(
                filters[idx],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? AppColors.purpleNeon : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTasksList(List<Assignment> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('No assignments here', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            const Text(
              'Click the AI icon in the header to parse a document!',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final a = list[idx];
        final isHighPriority = a.priorityScore >= 6.5;
        final borderGlow = a.isCompleted 
            ? null 
            : isHighPriority 
                ? AppColors.accentMagenta.withOpacity(0.2) 
                : null;

        return Dismissible(
          key: Key(a.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.2),
              borderRadius: AppRadii.radiusLg,
            ),
            child: const Icon(Icons.delete_outline, color: AppColors.danger),
          ),
          onDismissed: (_) {
            ref.read(assignmentsProvider.notifier).deleteAssignment(a.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Deleted task: ${a.title}')),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: GlassCard(
              borderColor: borderGlow,
              child: Row(
                children: [
                  // Complete checkbox
                  Checkbox(
                    activeColor: AppColors.purpleNeon,
                    value: a.isCompleted,
                    onChanged: (_) {
                      ref.read(assignmentsProvider.notifier).toggleAssignment(a.id);
                    },
                  ),
                  const SizedBox(width: 8),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: a.isCompleted ? AppColors.textMuted : AppColors.textPrimary,
                            decoration: a.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              a.courseName,
                              style: TextStyle(
                                color: a.isCompleted ? AppColors.textMuted : AppColors.cyberCyan,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Weight: ${a.weightage.toStringAsFixed(0)}%',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                            if (!a.isCompleted) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: (isHighPriority ? AppColors.danger : AppColors.electricBlue).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'P: ${a.priorityScore.toStringAsFixed(1)}',
                                  style: TextStyle(
                                    color: isHighPriority ? AppColors.danger : AppColors.electricBlue,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Due date info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('MMM dd').format(a.dueDate),
                        style: TextStyle(
                          color: a.isCompleted ? AppColors.textMuted : AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        a.submissionPlatform,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
