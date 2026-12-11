import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import 'admin_home_screen.dart';
import 'main_shell_screen.dart';

/// Layar pembuka otomatis 1,5 detik (`FR-1`, `DEC-9`) dengan pemulihan sesi token.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1500),
    this.autoNavigate = true,
  });

  final Duration duration;
  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _timerDone = false;
  bool _restoreDone = false;

  @override
  void initState() {
    super.initState();

    if (widget.autoNavigate) {
      _timer = Timer(widget.duration, () {
        _timerDone = true;
        _tryNavigate();
      });
      Future<void>.microtask(_restoreSession);
    }
  }

  Future<void> _restoreSession() async {
    try {
      await context.read<AuthProvider>().restoreSession();
    } finally {
      _restoreDone = true;
      _tryNavigate();
    }
  }

  void _tryNavigate() {
    if (!mounted || !_timerDone || !_restoreDone) {
      return;
    }

    final auth = context.read<AuthProvider>();
    final Widget target = auth.isAdmin
        ? const AdminHomeScreen()
        : const MainShellScreen();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => target,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.canvasPrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo_tunas_mekar_jaya.png',
                  width: 148,
                  height: 148,
                  fit: BoxFit.contain,
                  semanticLabel: 'Logo Tunas Mekar Jaya',
                ),
                const SizedBox(height: 16),
                Text(
                  'Tunas Mekar Jaya',
                  style: textTheme.titleLarge?.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Katalog & Pemesanan Tanaman Hias Praktis, Segar, dan Terpercaya',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
