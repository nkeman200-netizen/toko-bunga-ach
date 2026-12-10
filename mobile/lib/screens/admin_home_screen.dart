import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import 'change_password_screen.dart';
import 'main_shell_screen.dart';

/// Mode Admin Adaptif (`09` Staff 4 Modul vs `10` Owner 9 Modul) dalam satu aplikasi Flutter (`DEC-6`, `RULE-11`).
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  static const List<_AdminModuleItem> _operationalModules = [
    _AdminModuleItem(icon: Icons.dashboard_outlined, title: 'Dashboard'),
    _AdminModuleItem(icon: Icons.inventory_2_outlined, title: 'Katalog & Stok'),
    _AdminModuleItem(icon: Icons.receipt_long_outlined, title: 'Pesanan Masuk'),
    _AdminModuleItem(icon: Icons.star_border, title: 'Ulasan Pembeli'),
  ];

  static const List<_AdminModuleItem> _ownerModules = [
    _AdminModuleItem(icon: Icons.replay_outlined, title: 'Persetujuan Batal & Refund'),
    _AdminModuleItem(icon: Icons.local_offer_outlined, title: 'Voucher Diskon'),
    _AdminModuleItem(icon: Icons.group_outlined, title: 'Akun Karyawan'),
    _AdminModuleItem(icon: Icons.tune_outlined, title: 'Pengaturan Toko'),
    _AdminModuleItem(icon: Icons.bar_chart_outlined, title: 'Laporan Penjualan'),
  ];

  void _showModulePendingMessage(BuildContext context, String moduleTitle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Modul "$moduleTitle" akan aktif pada tahap pengembangan Epik 2–3.'),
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
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isOwner = auth.isOwner;
    final roleLabel = isOwner ? 'Pemilik Toko' : 'Staff Operasional';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Admin'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  border: Border.all(color: AppColors.brandSecondary),
                ),
                child: Text(
                  roleLabel,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.brandSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      user?.initials ?? 'TM',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.brandSecondary,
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
                          user?.nama ?? 'Pengelola Toko',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '-',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Operasional Harian', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          _ModuleGroupCard(
            items: _operationalModules
                .map(
                  (item) => _ModuleTileData(
                    icon: item.icon,
                    title: item.title,
                    onTap: () => _showModulePendingMessage(context, item.title),
                  ),
                )
                .toList(),
          ),
          if (isOwner) ...[
            const SizedBox(height: 20),
            Text('Manajemen Pemilik', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            _ModuleGroupCard(
              items: _ownerModules
                  .map(
                    (item) => _ModuleTileData(
                      icon: item.icon,
                      title: item.title,
                      onTap: () => _showModulePendingMessage(context, item.title),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 20),
          Text('Keamanan Akun', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          _ModuleGroupCard(
            items: [
              _ModuleTileData(
                icon: Icons.lock_outline,
                title: 'Ubah Kata Sandi',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChangePasswordScreen(),
                    ),
                  );
                },
              ),
              _ModuleTileData(
                icon: Icons.logout,
                title: 'Keluar',
                isDanger: true,
                showChevron: false,
                onTap: auth.isLoading ? null : () => _handleLogout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminModuleItem {
  const _AdminModuleItem({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;
}

class _ModuleTileData {
  const _ModuleTileData({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDanger = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final bool isDanger;
  final bool showChevron;
}

class _ModuleGroupCard extends StatelessWidget {
  const _ModuleGroupCard({required this.items});

  final List<_ModuleTileData> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(),
            InkWell(
              onTap: items[i].onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        items[i].icon,
                        size: 20,
                        color: items[i].isDanger ? AppColors.stateDanger : AppColors.inkPrimary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          items[i].title,
                          style: textTheme.bodyMedium?.copyWith(
                            color: items[i].isDanger ? AppColors.stateDanger : AppColors.inkPrimary,
                            fontWeight: items[i].isDanger ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (items[i].showChevron)
                        const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: AppColors.inkMuted,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
