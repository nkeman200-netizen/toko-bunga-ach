import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/navigation_provider.dart';
import '../widgets/guest_prompt_view.dart';
import 'beranda_guest_screen.dart';
import 'guest_prompt_screen.dart';

/// Cangkang navigasi utama 4 tab bawah (`Beranda | Favorit | Pesanan | Akun`)
/// beserta App Bar Keranjang & Notifikasi (`DEC-10`).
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

  void _showAuthPendingMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur masuk dan daftar akun akan aktif pada tahap autentikasi (E1-S2).',
        ),
      ),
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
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
          GuestPromptView(
            icon: Icons.favorite_border,
            title: 'Simpan Tanaman Favoritmu',
            subtitle: 'Masuk untuk menyimpan daftar tanaman incaranmu di sini.',
            onLoginTap: () => _showAuthPendingMessage(context),
            onRegisterTap: () => _showAuthPendingMessage(context),
          ),
          GuestPromptView(
            icon: Icons.receipt_long_outlined,
            title: 'Pantau Pesananmu di Sini',
            subtitle: 'Masuk untuk melihat status pembayaran, pengiriman, dan riwayat belanja.',
            onLoginTap: () => _showAuthPendingMessage(context),
            onRegisterTap: () => _showAuthPendingMessage(context),
          ),
          GuestPromptView(
            icon: Icons.person_outline,
            title: 'Masuk ke Tunas Mekar Jaya',
            subtitle: 'Masuk atau buat akun untuk mulai memesan tanaman hias.',
            onLoginTap: () => _showAuthPendingMessage(context),
            onRegisterTap: () => _showAuthPendingMessage(context),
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
