import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/features/auth/providers/auth_provider.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      Navigator.of(context).pushReplacementNamed('/rekap');
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed('/ijin');
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).logout();
    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.containerMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.neutralBg,
                    child: Icon(Icons.person, color: AppColors.slate, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.inlineGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? '-',
                          style: AppTextStyles.headlineMd,
                        ),
                        if ((user?.position ?? '').isNotEmpty)
                          Text(user!.position!, style: AppTextStyles.bodyMd),
                        Text(user?.email ?? '-', style: AppTextStyles.bodyMd),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.stackGap),
            PrimaryButton(
              label: 'Logout',
              icon: Icons.logout,
              variant: PrimaryButtonVariant.outlined,
              color: AppColors.error,
              onPressed: () => _logout(context, ref),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}
