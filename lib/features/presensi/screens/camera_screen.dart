import 'package:flutter/material.dart';

/// Placeholder sementara (Tahap 4) — akan dilengkapi pada Tahap 5.
class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key, required this.mode});

  final String mode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Presensi ${mode == 'masuk' ? 'Masuk' : 'Pulang'}'),
      ),
      body: const Center(child: Text('Kamera presensi segera hadir')),
    );
  }
}
