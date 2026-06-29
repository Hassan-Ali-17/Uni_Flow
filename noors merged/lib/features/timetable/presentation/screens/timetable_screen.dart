import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../widgets/scan_animation.dart';
import '../../domain/models/class_session.dart';
import '../providers/timetable_provider.dart';

class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  int _selectedDay = DateTime.now().weekday; // 1 = Mon, 7 = Sun
  bool _isScanning = false;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  void _triggerOcrImport() {
    setState(() => _isScanning = true);
    // Simulating OCR parsing delay of a template timetable image
    Future.delayed(const Duration(milliseconds: 2000), () async {
      final notifier = ref.read(timetableProvider.notifier);
      
      // Seed imported class session
      final imported = ClassSession(
        id: const Uuid().v4(),
        courseCode: 'CS-308',
        courseName: 'Computer Networks',
        instructor: 'Dr. Zafar',
        location: 'Lab 5 (Network Wing)',
        dayOfWeek: _selectedDay,
        startTime: '14:30',
        endTime: '16:00',
      );

      final error = await notifier.addSession(imported);
      
      if (mounted) {
        setState(() => _isScanning = false);
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: AppColors.danger,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Successfully parsed and added Computer Networks class!"),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    });
  }

  void _showAddClassDialog() {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: 'CS-');
    final roomCtrl = TextEditingController();
    final teacherCtrl = TextEditingController();
    String startVal = '09:00';
    String endVal = '10:30';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundGradEnd,
          title: Text('Add Class Session', style: AppTypography.titleLarge),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Course Name'), style: const TextStyle(color: Colors.white)),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Course Code'), style: const TextStyle(color: Colors.white)),
                TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Location / Room'), style: const TextStyle(color: Colors.white)),
                TextField(controller: teacherCtrl, decoration: const InputDecoration(labelText: 'Instructor'), style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: startVal,
                        dropdownColor: AppColors.backgroundGradEnd,
                        decoration: const InputDecoration(labelText: 'Start'),
                        style: const TextStyle(color: Colors.white),
                        items: ['09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', '16:00']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => startVal = v ?? startVal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: endVal,
                        dropdownColor: AppColors.backgroundGradEnd,
                        decoration: const InputDecoration(labelText: 'End'),
                        style: const TextStyle(color: Colors.white),
                        items: ['10:30', '11:30', '12:30', '13:30', '14:30', '15:30', '16:30', '17:30']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => endVal = v ?? endVal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty) return;
                final newClass = ClassSession(
                  id: const Uuid().v4(),
                  courseCode: codeCtrl.text,
                  courseName: nameCtrl.text,
                  instructor: teacherCtrl.text,
                  location: roomCtrl.text,
                  dayOfWeek: _selectedDay,
                  startTime: startVal,
                  endTime: endVal,
                );
                final error = await ref.read(timetableProvider.notifier).addSession(newClass);
                if (mounted) {
                  Navigator.pop(context);
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error), backgroundColor: AppColors.danger),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(timetableProvider);
    final dayClasses = classes.where((c) => c.dayOfWeek == _selectedDay).toList();

    // Sort classes chronologically by start time
    dayClasses.sort((a, b) => a.startTime.compareTo(b.startTime));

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
              _buildDayTabs(),
              const SizedBox(height: 24),
              Expanded(
                child: ScanAnimation(
                  active: _isScanning,
                  child: _buildClassesList(dayClasses),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0), // elevate above navbar
        child: FloatingActionButton(
          backgroundColor: AppColors.electricBlue,
          onPressed: _showAddClassDialog,
          child: const Icon(Icons.add, color: Colors.white),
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
            Text('Intelligent Schedule', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 4),
            Text('Timetable', style: AppTypography.displayMedium),
          ],
        ),
        IconButton(
          onPressed: _isScanning ? null : _triggerOcrImport,
          icon: const Icon(Icons.document_scanner_outlined, color: AppColors.cyberCyan, size: 28),
          tooltip: 'Scan Timetable OCR',
        ),
      ],
    );
  }

  Widget _buildDayTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (idx) {
        final dayNum = idx + 1;
        final active = dayNum == _selectedDay;
        return InkWell(
          onTap: () => setState(() => _selectedDay = dayNum),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: AppAnimations.quick,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: active ? AppColors.electricBlue.withOpacity(0.12) : Colors.white.withOpacity(0.03),
              border: Border.all(
                color: active ? AppColors.electricBlue.withOpacity(0.4) : Colors.transparent,
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                _days[idx],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? AppColors.electricBlue : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildClassesList(List<ClassSession> dayClasses) {
    if (dayClasses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('No classes scheduled', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            const Text(
              'Add manual entries or press scanner above to mock-OCR import.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: dayClasses.length,
      itemBuilder: (context, idx) {
        final c = dayClasses[idx];

        return Dismissible(
          key: Key(c.id),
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
            ref.read(timetableProvider.notifier).deleteSession(c.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Deleted ${c.courseName}')),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: GlassCard(
              child: Row(
                children: [
                  // Timing column
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.startTime,
                        style: AppTypography.statsText.copyWith(fontSize: 18, color: AppColors.textPrimary),
                      ),
                      Text(
                        c.endTime,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  // Divider
                  Container(
                    width: 1,
                    height: 48,
                    color: Colors.white.withOpacity(0.08),
                  ),
                  const SizedBox(width: 20),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.courseName,
                          style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.room_outlined, color: AppColors.textSecondary, size: 14),
                            const SizedBox(width: 4),
                            Text(c.location, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            const SizedBox(width: 12),
                            const Icon(Icons.person_outline, color: AppColors.textSecondary, size: 14),
                            const SizedBox(width: 4),
                            Text(c.instructor, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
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
