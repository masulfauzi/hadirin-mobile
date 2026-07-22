import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/core/utils/error_translator.dart';
import 'package:hadirin_mobile/features/presensi/providers/presensi_provider.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';

class KonfirmasiScreen extends ConsumerStatefulWidget {
  const KonfirmasiScreen({
    super.key,
    required this.mode,
    required this.photoPath,
  });

  final String mode;
  final String photoPath;

  @override
  ConsumerState<KonfirmasiScreen> createState() => _KonfirmasiScreenState();
}

class _KonfirmasiScreenState extends ConsumerState<KonfirmasiScreen> {
  Position? _position;
  bool _isLoadingLocation = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  final DateTime _capturedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final position = await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 10),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _isLoadingLocation = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _position = null;
        _isLoadingLocation = false;
      });
    }
  }

  Future<String> _compressPhoto(String path) async {
    final targetPath =
        '${path.substring(0, path.lastIndexOf('.'))}_compressed.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      path,
      targetPath,
      minWidth: 1080,
      minHeight: 1080,
      quality: 85,
    );
    return result?.path ?? path;
  }

  Future<void> _submit() async {
    final position = _position;
    if (position == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final compressedPath = await _compressPhoto(widget.photoPath);
      final repository = ref.read(presensiRepositoryProvider);
      final photo = File(compressedPath);
      if (widget.mode == 'masuk') {
        await repository.clockIn(
          photo: photo,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } else {
        await repository.clockOut(
          photo: photo,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.mode == 'masuk'
                ? 'Presensi masuk berhasil.'
                : 'Presensi pulang berhasil.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _errorMessage = translateApiError(e);
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Presensi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.containerMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Image.file(File(widget.photoPath), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: AppSpacing.stackGap),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.access_time,
                      label: 'Waktu',
                      value:
                          '${DateFormatter.fullDate(_capturedAt)} • ${DateFormatter.time(_capturedAt)}',
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Lokasi',
                      value: _isLoadingLocation
                          ? 'Mencari lokasi...'
                          : _position == null
                          ? 'Lokasi tidak tersedia'
                          : '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}',
                      valueColor: _position == null && !_isLoadingLocation
                          ? AppColors.error
                          : null,
                    ),
                  ],
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.stackGap),
                Text(
                  _errorMessage!,
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.stackGap),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Ambil Ulang',
                      icon: Icons.replay,
                      variant: PrimaryButtonVariant.outlined,
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.inlineGap),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: 'Kirim',
                      icon: Icons.send,
                      isLoading: _isSubmitting,
                      onPressed: _position == null ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.slate),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bodyMd),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.bodyMd.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
