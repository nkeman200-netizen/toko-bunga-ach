import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const TunasMekarJayaApp());
}

/// Cangkang utama aplikasi Tunas Mekar Jaya (terkunci ThemeMode.light).
class TunasMekarJayaApp extends StatelessWidget {
  const TunasMekarJayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tunas Mekar Jaya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: const BootstrapPlaceholderScreen(),
    );
  }
}

/// Layar kerangka Epik 0 sebelum fitur Epik 1 (Splash & Beranda) dibangun via /feature-spec.
class BootstrapPlaceholderScreen extends StatelessWidget {
  const BootstrapPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tunas Mekar Jaya'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: AppColors.surfaceSoft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tunas Mekar Jaya',
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kerangka Epik 0 siap. Fitur katalog & transaksi akan dibangun mulai Epik 1.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
