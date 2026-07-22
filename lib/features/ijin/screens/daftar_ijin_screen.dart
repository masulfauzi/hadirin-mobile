import 'package:flutter/material.dart';
import 'package:hadirin_mobile/shared/widgets/app_bottom_nav.dart';

/// Placeholder sementara (Tahap 4) — akan dilengkapi pada Tahap 7.
class DaftarIjinScreen extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Ijin')),
      body: const Center(child: Text('Daftar ijin segera hadir')),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (index) => _onNavTap(context, index),
      ),
    );
  }
}
