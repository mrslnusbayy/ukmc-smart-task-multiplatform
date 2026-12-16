import 'package:material_ui/material_ui.dart';

import 'screens/access_screen.dart';
import 'config/app_config.dart';

void main() => runApp(const SmartTaskApp());

class SmartTaskApp extends StatelessWidget {
  const SmartTaskApp({super.key, this.config = const AppConfig()});
  final AppConfig config;
  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xff2855cf))
        .copyWith(
          primary: const Color(0xff244fc5),
          surface: Colors.white,
          secondaryContainer: const Color(0xffe4ecff),
          onSecondaryContainer: const Color(0xff163fae),
          onSurface: const Color(0xff172139),
          onSurfaceVariant: const Color(0xff505c72),
          outlineVariant: const Color(0xffdce2ec),
        );
    return MaterialApp(
      title: 'UKMC Smart Task',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
      ),
      home: AccessScreen(config: config),
    );
  }
}
