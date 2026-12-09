import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/navigation_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const TunasMekarJayaApp());
}

/// Cangkang utama aplikasi Tunas Mekar Jaya (terkunci ThemeMode.light).
class TunasMekarJayaApp extends StatelessWidget {
  const TunasMekarJayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NavigationProvider(),
      child: MaterialApp(
        title: 'Tunas Mekar Jaya',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
      ),
    );
  }
}
