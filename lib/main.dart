import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';
import 'package:hadirin_mobile/shared/widgets/status_chip.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const ProviderScope(child: HadirinApp()));
}

class HadirinApp extends StatelessWidget {
  const HadirinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadir.in',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.light,
      home: const _WidgetDemoScreen(),
    );
  }
}

/// Halaman demo sementara (Tahap 2) untuk menampilkan widget dasar.
/// Akan digantikan oleh alur splash -> login -> home pada tahap berikutnya.
class _WidgetDemoScreen extends StatefulWidget {
  const _WidgetDemoScreen();

  @override
  State<_WidgetDemoScreen> createState() => _WidgetDemoScreenState();
}

class _WidgetDemoScreenState extends State<_WidgetDemoScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Widget Demo')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.containerMargin),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Presensi Hari Ini', style: AppTextStyles.headlineMd),
                const SizedBox(height: AppSpacing.inlineGap),
                const Wrap(
                  spacing: 8,
                  children: [
                    StatusChip(label: 'On-Time', variant: StatusChipVariant.success),
                    StatusChip(label: 'Late', variant: StatusChipVariant.warning),
                    StatusChip(label: 'Absent', variant: StatusChipVariant.error),
                  ],
                ),
                const SizedBox(height: AppSpacing.stackGap),
                PrimaryButton(label: 'Clock In', color: AppColors.success, onPressed: () {}),
                const SizedBox(height: AppSpacing.inlineGap),
                PrimaryButton(
                  label: 'Ambil Ulang',
                  variant: PrimaryButtonVariant.outlined,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
    );
  }
}
