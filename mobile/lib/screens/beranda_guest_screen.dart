import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Beranda Guest awal (`07a` & `07b` Penpot) sebelum terhubung ke API katalog penuh (`E2-S3`).
class BerandaGuestScreen extends StatelessWidget {
  const BerandaGuestScreen({
    super.key,
    this.isOffline = false,
    this.onRetry,
    this.onPreviewTap,
  });

  final bool isOffline;
  final VoidCallback? onRetry;
  final VoidCallback? onPreviewTap;

  static const _previewItems = [
    _PreviewProduct(
      name: 'Monstera Deliciosa',
      meta: 'Pot 20 cm • Media sekam',
      priceLabel: 'Rp 145.000',
      icon: Icons.eco_outlined,
    ),
    _PreviewProduct(
      name: 'Pot Terakota Polos',
      meta: 'Diameter 20 cm • Stok 12',
      priceLabel: 'Rp 35.000',
      icon: Icons.yard_outlined,
    ),
  ];

  void _showPreviewFeedback(BuildContext context) {
    if (onPreviewTap != null) {
      onPreviewTap!();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pencarian dan detail katalog dinamis akan aktif pada tahap Etalase (E2-S3).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isOffline) ...[
          _OfflineBanner(
            onRetry: () {
              if (onRetry != null) {
                onRetry!();
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Memeriksa koneksi internet...')),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
        InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
          onTap: () => _showPreviewFeedback(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 20,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cari tanaman hias, pot, atau media tanam...',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Katalog Pilihan',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ..._previewItems.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PreviewProductCard(
              item: item,
              onTap: () => _showPreviewFeedback(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarmPaper,
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        border: Border.all(color: AppColors.stateWarning),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_outlined,
            size: 20,
            color: AppColors.stateWarning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tidak ada koneksi internet',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.inkPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _PreviewProductCard extends StatelessWidget {
  const _PreviewProductCard({
    required this.item,
    required this.onTap,
  });

  final _PreviewProduct item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Icon(
                  item.icon,
                  size: 28,
                  color: AppColors.brandSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.meta,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.priceLabel,
                      style: AppTheme.tabular(
                        textTheme.titleMedium!.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewProduct {
  const _PreviewProduct({
    required this.name,
    required this.meta,
    required this.priceLabel,
    required this.icon,
  });

  final String name;
  final String meta;
  final String priceLabel;
  final IconData icon;
}
