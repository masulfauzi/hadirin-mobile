import 'package:flutter/material.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';

/// Placeholder sementara (Tahap 4) — akan dilengkapi pada Tahap 6.
class RekapScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Presensi')),
      body: const Center(child: Text('Rekap presensi segera hadir')),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}
