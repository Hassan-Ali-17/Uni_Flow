import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/services/hive_service.dart';
import 'core/services/router_service.dart';
import 'core/theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize local database caching
  await HiveService.init();

  runApp(
    const ProviderScope(
      child: UniFlowApp(),
    ),
  );
}

class UniFlowApp extends ConsumerWidget {
  const UniFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'UniFlow Operating System',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.electricBlue,
        scaffoldBackgroundColor: AppColors.background,
        // Global visual defaults matching restrained futurism style
        colorScheme: const ColorScheme.dark(
          primary: AppColors.electricBlue,
          secondary: AppColors.cyberCyan,
          surface: AppColors.cardBg,
          error: AppColors.danger,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
      ),
    );
  }
}
