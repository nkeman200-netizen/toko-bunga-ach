import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Komponen ajakan masuk (*Guest Prompt*) tunggal untuk 5 titik privat:
/// tab Favorit, Pesanan, Akun, serta layar Keranjang dan Notifikasi.
class GuestPromptView extends StatelessWidget {
  const GuestPromptView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onLoginTap,
    required this.onRegisterTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Icon(
                icon,
                size: 30,
                color: AppColors.brandSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.inkMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onLoginTap,
                child: const Text('Masuk'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onRegisterTap,
                child: const Text('Daftar Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
