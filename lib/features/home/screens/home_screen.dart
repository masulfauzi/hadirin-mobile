import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/core/utils/error_translator.dart';
import 'package:hadirin_mobile/features/auth/providers/auth_provider.dart';
import 'package:hadirin_mobile/features/home/providers/home_provider.dart';
import 'package:hadirin_mobile/features/presensi/models/presensi_model.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';
import 'package:hadirin_mobile/shared/widgets/status_chip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 1:
        Navigator.of(context).pushNamed('/rekap');
      case 2:
        Navigator.of(context).pushNamed('/ijin');
      case 3:
        Navigator.of(context).pushNamed('/profil');
    }
  }

  Future<void> _openCamera(
    BuildContext context,
    WidgetRef ref,
    String mode,
  ) async {
    final result = await Navigator.of(
      context,
    ).pushNamed('/presensi/camera', arguments: mode);
    if (result == true) {
      ref.invalidate(presensiTodayProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;
    final today = ref.watch(presensiTodayProvider);
    final location = ref.watch(locationStatusProvider);
    final now = ref.watch(currentTimeProvider).value ?? DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(presensiTodayProvider);
            ref.invalidate(locationStatusProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.containerMargin),
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.neutralBg,
                    child: Icon(Icons.person, color: AppColors.slate),
                  ),
                  const SizedBox(width: AppSpacing.inlineGap),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? '-',
                        style: AppTextStyles.bodyLg.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if ((user?.position ?? '').isNotEmpty)
                        Text(user!.position!, style: AppTextStyles.bodyMd),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.stackGap),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Presensi Hari Ini',
                            style: AppTextStyles.headlineMd,
                          ),
                        ),
                        _GpsStatusChip(location: location),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormatter.fullDate(now)} • ${DateFormatter.time(now)}',
                      style: AppTextStyles.bodyMd,
                    ),
                    const SizedBox(height: AppSpacing.stackGap),
                    today.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (error, _) => _TodayError(
                        error: error,
                        onRetry: () => ref.invalidate(presensiTodayProvider),
                      ),
                      data: (value) => _TodayContent(
                        today: value,
                        onClockIn: () => _openCamera(context, ref, 'masuk'),
                        onClockOut: () => _openCamera(context, ref, 'pulang'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}

class _GpsStatusChip extends StatelessWidget {
  const _GpsStatusChip({required this.location});

  final AsyncValue location;

  @override
  Widget build(BuildContext context) {
    return location.when(
      loading: () => const StatusChip(
        label: 'Mengecek GPS...',
        variant: StatusChipVariant.neutral,
      ),
      error: (_, _) => const StatusChip(
        label: 'GPS Error',
        variant: StatusChipVariant.error,
      ),
      data: (value) => value == null
          ? const StatusChip(
              label: 'GPS Nonaktif',
              variant: StatusChipVariant.error,
            )
          : const StatusChip(
              label: 'GPS Aktif',
              variant: StatusChipVariant.success,
            ),
    );
  }
}

class _TodayError extends StatelessWidget {
  const _TodayError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
    );
  }
}

class _TodayContent extends StatelessWidget {
  const _TodayContent({
    required this.today,
    required this.onClockIn,
    required this.onClockOut,
  });

  final PresensiTodayModel today;
  final VoidCallback onClockIn;
  final VoidCallback onClockOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (today.clockIn != null)
          _TimeRow(label: 'Jam Masuk', time: today.clockIn!),
        if (today.clockOut != null)
          _TimeRow(label: 'Jam Pulang', time: today.clockOut!),
        if (today.clockIn != null || today.clockOut != null)
          const SizedBox(height: AppSpacing.stackGap),
        switch (today.status) {
          PresensiStatus.belumMasuk => PrimaryButton(
            label: 'Clock In',
            icon: Icons.fingerprint,
            color: AppColors.success,
            height: 56,
            onPressed: onClockIn,
          ),
          PresensiStatus.sudahMasuk => PrimaryButton(
            label: 'Clock Out',
            icon: Icons.fingerprint,
            height: 56,
            onPressed: onClockOut,
          ),
          PresensiStatus.sudahPulang => const PrimaryButton(
            label: 'Presensi Selesai',
            icon: Icons.check_circle,
            height: 56,
            onPressed: null,
          ),
        },
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.label, required this.time});

  final String label;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMd),
          Text(
            DateFormatter.time(time),
            style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
