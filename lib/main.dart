import 'package:flutter/material.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';

// Global theme notifier to dynamically toggle light/dark modes
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Clean Architecture dependency injection
  ServiceLocator.init();
  
  runApp(const PascoHistoriaApp());
}

class PascoHistoriaApp extends StatelessWidget {
  const PascoHistoriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Pasco Historia y Cultura',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          home: const CerroCulturalDashboard(),
        );
      },
    );
  }
}
