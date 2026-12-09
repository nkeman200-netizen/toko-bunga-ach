import 'package:material_ui/material_ui.dart';

import '../widgets/guest_prompt_view.dart';

/// Layar pembungkus rute push untuk halaman Keranjang (`07f`) & Notifikasi (`07g`) bagi Guest.
class GuestPromptScreen extends StatelessWidget {
  const GuestPromptScreen({
    super.key,
    required this.appBarTitle,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String appBarTitle;
  final IconData icon;
  final String title;
  final String subtitle;

  void _showAuthPendingMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur masuk dan daftar akun akan aktif pada tahap autentikasi (E1-S2).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: GuestPromptView(
        icon: icon,
        title: title,
        subtitle: subtitle,
        onLoginTap: () => _showAuthPendingMessage(context),
        onRegisterTap: () => _showAuthPendingMessage(context),
      ),
    );
  }
}
