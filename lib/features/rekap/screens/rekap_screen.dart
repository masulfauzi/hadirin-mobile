import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/core/utils/error_translator.dart';
import 'package:hadirin_mobile/features/rekap/models/rekap_item_model.dart';
import 'package:hadirin_mobile/features/rekap/providers/rekap_provider.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';
import 'package:hadirin_mobile/shared/widgets/status_chip.dart';

class RekapScreen extends ConsumerWidget {
  const RekapScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed('/ijin');
    } else if (index == 3) {
      Navigator.of(context).pushReplacementNamed('/profil');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedRekapMonthProvider);
    final rekap = ref.watch(rekapListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Presensi')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(rekapListProvider),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.containerMargin),
          children: [
            AppCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => ref
                        .read(selectedRekapMonthProvider.notifier)
                        .goToPreviousMonth(),
                  ),
                  Column(
                    children: [
                      Text(
                        DateFormatter.monthYear(month),
                        style: AppTextStyles.headlineMd,
                      ),
                      Text('Ringkasan Kehadiran', style: AppTextStyles.bodyMd),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => ref
                        .read(selectedRekapMonthProvider.notifier)
                        .goToNextMonth(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.stackGap),
            rekap.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => _RekapError(
                error: error,
                onRetry: () => ref.invalidate(rekapListProvider),
              ),
              data: (items) => _RekapContent(items: items),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}

class _RekapError extends StatelessWidget {
  const _RekapError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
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
    );
  }
}

class _RekapContent extends StatelessWidget {
  const _RekapContent({required this.items});

  final List<RekapItemModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(
              Icons.event_busy_outlined,
              color: AppColors.slate,
              size: 40,
            ),
            const SizedBox(height: AppSpacing.inlineGap),
            Text(
              'Belum ada data presensi di bulan ini.',
              style: AppTextStyles.bodyMd,
            ),
          ],
        ),
      );
    }

    final totalHadir = items
        .where((item) => item.status == RekapStatus.hadir)
        .length;
    final totalTerlambat = items
        .where((item) => item.status == RekapStatus.terlambat)
        .length;
    final totalIjin = items
        .where((item) => item.status == RekapStatus.ijin)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Hadir',
                value: totalHadir,
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: AppSpacing.inlineGap),
            Expanded(
              child: _StatCard(
                label: 'Terlambat',
                value: totalTerlambat,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.inlineGap),
            Expanded(
              child: _StatCard(
                label: 'Ijin',
                value: totalIjin,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.stackGap),
        Text('Daftar Kehadiran', style: AppTextStyles.headlineMd),
        const SizedBox(height: AppSpacing.inlineGap),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _RekapTile(item: item),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTextStyles.headlineLg.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.bodyMd, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _RekapTile extends StatelessWidget {
  const _RekapTile({required this.item});

  final RekapItemModel item;

  ({String label, StatusChipVariant variant}) get _statusInfo {
    switch (item.status) {
      case RekapStatus.hadir:
        return (label: 'Hadir', variant: StatusChipVariant.success);
      case RekapStatus.terlambat:
        return (label: 'Terlambat', variant: StatusChipVariant.warning);
      case RekapStatus.ijin:
        return (label: 'Ijin', variant: StatusChipVariant.info);
      case RekapStatus.alpa:
        return (label: 'Alpa', variant: StatusChipVariant.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo;
    final timeLabel = item.clockIn != null && item.clockOut != null
        ? '${DateFormatter.time(item.clockIn!)} - ${DateFormatter.time(item.clockOut!)}'
        : '-- : --';

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.neutralBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                Text(
                  DateFormatter.monthShort(item.date),
                  style: AppTextStyles.labelSm,
                ),
                Text(
                  '${item.date.day}',
                  style: AppTextStyles.headlineMd.copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.inlineGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeLabel,
                  style: AppTextStyles.bodyLg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((item.keterangan ?? '').isNotEmpty)
                  Text(item.keterangan!, style: AppTextStyles.bodyMd),
              ],
            ),
          ),
          StatusChip(label: status.label, variant: status.variant),
        ],
      ),
    );
  }
}
