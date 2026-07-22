import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/core/utils/error_translator.dart';
import 'package:hadirin_mobile/features/ijin/models/ijin_model.dart';
import 'package:hadirin_mobile/features/ijin/providers/ijin_provider.dart';
import 'package:hadirin_mobile/features/ijin/screens/pengajuan_ijin_screen.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';
import 'package:hadirin_mobile/shared/widgets/status_chip.dart';

class DaftarIjinScreen extends ConsumerWidget {
  const DaftarIjinScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      Navigator.of(context).pushReplacementNamed('/rekap');
    } else if (index == 3) {
      Navigator.of(context).pushReplacementNamed('/profil');
    }
  }

  Future<void> _openForm(BuildContext context, WidgetRef ref) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PengajuanIjinScreen()),
    );
    if (result == true) {
      ref.invalidate(ijinListProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ijinList = ref.watch(ijinListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Ijin')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ijinListProvider),
        child: ijinList.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _IjinError(
            error: error,
            onRetry: () => ref.invalidate(ijinListProvider),
          ),
          data: (items) => _IjinListView(items: items),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}

class _IjinError extends StatelessWidget {
  const _IjinError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.containerMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppSpacing.inlineGap),
            Text(
              translateApiError(error),
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.inlineGap),
            PrimaryButton(
              label: 'Coba Lagi',
              variant: PrimaryButtonVariant.outlined,
              height: 44,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _IjinListView extends StatelessWidget {
  const _IjinListView({required this.items});

  final List<IjinModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Icon(Icons.assignment_outlined, color: AppColors.slate, size: 40),
          SizedBox(height: AppSpacing.inlineGap),
          Text(
            'Belum ada pengajuan ijin.',
            style: TextStyle(color: AppColors.slate),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.containerMargin),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _IjinTile(item: items[index]),
    );
  }
}

class _IjinTile extends StatelessWidget {
  const _IjinTile({required this.item});

  final IjinModel item;

  ({String label, StatusChipVariant variant}) get _statusInfo {
    switch (item.status) {
      case IjinStatus.approved:
        return (label: 'Disetujui', variant: StatusChipVariant.success);
      case IjinStatus.rejected:
        return (label: 'Ditolak', variant: StatusChipVariant.error);
      case IjinStatus.pending:
        return (label: 'Diajukan', variant: StatusChipVariant.neutral);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo;
    final days = item.tanggalSelesai.difference(item.tanggalMulai).inDays + 1;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              item.jenis == JenisIjin.sakit
                  ? Icons.medical_services_outlined
                  : Icons.badge_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.inlineGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.jenis.label,
                  style: AppTextStyles.bodyLg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${DateFormatter.shortDate(item.tanggalMulai)} • $days Hari',
                  style: AppTextStyles.bodyMd,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(label: status.label, variant: status.variant),
              const SizedBox(height: 4),
              Text('Ref: #${item.id}', style: AppTextStyles.labelSm),
            ],
          ),
        ],
      ),
    );
  }
}
