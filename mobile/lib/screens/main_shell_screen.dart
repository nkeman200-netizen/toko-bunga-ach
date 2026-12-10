import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/guest_prompt_view.dart';
import 'beranda_guest_screen.dart';
import 'change_password_screen.dart';
import 'guest_prompt_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Cangkang navigasi utama 4 tab bawah (`Beranda | Favorit | Pesanan | Akun`)
/// beserta App Bar Keranjang & Notifikasi (`DEC-10`) yang adaptif Guest vs Customer.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({
    super.key,
    this.isOffline = false,
  });

  final bool isOffline;

  static const _tabTitles = [
    'Beranda',
    'Favorit',
    'Pesanan',
    'Akun',
  ];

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

  void _openCartPrompt(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GuestPromptScreen(
          appBarTitle: 'Keranjang',
          icon: Icons.shopping_cart_outlined,
          title: 'Keranjang Belanja',
          subtitle: 'Masuk untuk menambahkan tanaman ke keranjang dan mulai checkout.',
          emptyTitle: 'Keranjang Belanja Kosong',
          emptySubtitle: 'Tambahkan tanaman hias pilihanmu untuk mulai checkout.',
        ),
      ),
    );
  }

  void _openNotificationPrompt(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GuestPromptScreen(
          appBarTitle: 'Notifikasi',
          icon: Icons.notifications_none_outlined,
          title: 'Kotak Masuk Notifikasi',
          subtitle: 'Masuk untuk menerima kabar pembayaran, pengiriman, dan status pesananmu.',
          emptyTitle: 'Belum Ada Notifikasi',
          emptySubtitle: 'Kabar pembayaran dan status pesananmu akan muncul di sini.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
    final auth = context.watch<AuthProvider>();
    final activeIndex = navigation.currentIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabTitles[activeIndex]),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            onPressed: () => _openCartPrompt(context),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => _openNotificationPrompt(context),
            icon: const Icon(Icons.notifications_none_outlined),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: IndexedStack(
        index: activeIndex,
        children: [
          BerandaGuestScreen(isOffline: isOffline),
          if (auth.isAuthenticated)
            EmptyStateView(
              icon: Icons.favorite_border,
              title: 'Belum Ada Tanaman Favorit',
              subtitle: 'Tandai tanaman favoritmu di katalog agar mudah ditemukan nanti.',
              actionLabel: 'Jelajahi Katalog',
              onActionTap: () => navigation.setIndex(0),
            )
          else
            GuestPromptView(
              icon: Icons.favorite_border,
              title: 'Simpan Tanaman Favoritmu',
              subtitle: 'Masuk untuk menyimpan daftar tanaman incaranmu di sini.',
              onLoginTap: () => _openLogin(context),
              onRegisterTap: () => _openRegister(context),
            ),
          if (auth.isAuthenticated)
            EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'Belum Ada Pesanan',
              subtitle: 'Pesanan yang kamu buat akan tampil di sini beserta status pengirimannya.',
              actionLabel: 'Mulai Belanja',
              onActionTap: () => navigation.setIndex(0),
            )
          else
            GuestPromptView(
              icon: Icons.receipt_long_outlined,
              title: 'Pantau Pesananmu di Sini',
              subtitle: 'Masuk untuk melihat status pembayaran, pengiriman, dan riwayat belanja.',
              onLoginTap: () => _openLogin(context),
              onRegisterTap: () => _openRegister(context),
            ),
          if (auth.isAuthenticated && auth.user != null)
            _CustomerAccountTab(user: auth.user!)
          else
            GuestPromptView(
              icon: Icons.person_outline,
              title: 'Masuk ke Tunas Mekar Jaya',
              subtitle: 'Masuk atau buat akun untuk mulai memesan tanaman hias.',
              onLoginTap: () => _openLogin(context),
              onRegisterTap: () => _openRegister(context),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.borderSubtle),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: activeIndex,
          onTap: navigation.setIndex,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'Favorit',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Akun',
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerAccountTab extends StatelessWidget {
  const _CustomerAccountTab({required this.user});

  final UserModel user;

  void _showPendingMenu(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Menu "$label" akan aktif pada tahap pengembangan berikutnya.'),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final navigation = context.read<NavigationProvider>();
    await auth.logout();
    navigation.setIndex(0);

    if (!context.mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.canvasPrimary,
                  child: Text(
                    user.initials,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.canvasPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nama,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Material(
            color: AppColors.canvasPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Ubah Kata Sandi'),
                  trailing: const Icon(Icons.chevron_right),
                  minVerticalPadding: 12,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Edit Profil'),
                  trailing: const Icon(Icons.chevron_right),
                  minVerticalPadding: 12,
                  onTap: () => _showPendingMenu(context, 'Edit Profil'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Buku Alamat'),
                  trailing: const Icon(Icons.chevron_right),
                  minVerticalPadding: 12,
                  onTap: () => _showPendingMenu(context, 'Buku Alamat'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Pusat Bantuan'),
                  trailing: const Icon(Icons.chevron_right),
                  minVerticalPadding: 12,
                  onTap: () => _showPendingMenu(context, 'Pusat Bantuan'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: auth.isLoading ? null : () => _handleLogout(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.stateDanger,
                side: const BorderSide(color: AppColors.stateDanger),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ),
        ],
      ),
    );
  }
}
