import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/guest_prompt_view.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Layar pembungkus rute push untuk halaman Keranjang (`07f`) & Notifikasi (`07g`).
class GuestPromptScreen extends StatelessWidget {
  const GuestPromptScreen({
    super.key,
    required this.appBarTitle,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.emptyTitle,
    this.emptySubtitle,
  });

  final String appBarTitle;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? emptyTitle;
  final String? emptySubtitle;

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: auth.isAuthenticated
          ? EmptyStateView(
              icon: icon,
              title: emptyTitle ?? title,
              subtitle: emptySubtitle ?? subtitle,
              actionLabel: 'Jelajahi Katalog',
              onActionTap: () {
                context.read<NavigationProvider>().setIndex(0);
                Navigator.of(context).pop();
              },
            )
          : GuestPromptView(
              icon: icon,
              title: title,
              subtitle: subtitle,
              onLoginTap: () => _openLogin(context),
              onRegisterTap: () => _openRegister(context),
            ),
    );
  }
}
