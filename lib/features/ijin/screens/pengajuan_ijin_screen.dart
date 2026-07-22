import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/core/utils/error_translator.dart';
import 'package:hadirin_mobile/features/ijin/models/ijin_model.dart';
import 'package:hadirin_mobile/features/ijin/providers/ijin_provider.dart';
import 'package:hadirin_mobile/shared/widgets/app_card.dart';
import 'package:hadirin_mobile/shared/widgets/primary_button.dart';

class PengajuanIjinScreen extends ConsumerStatefulWidget {
  const PengajuanIjinScreen({super.key});

  @override
  ConsumerState<PengajuanIjinScreen> createState() =>
      _PengajuanIjinScreenState();
}

class _PengajuanIjinScreenState extends ConsumerState<PengajuanIjinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keteranganController = TextEditingController();

  JenisIjin? _jenis;
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isMulai}) async {
    final initial =
        (isMulai ? _tanggalMulai : _tanggalSelesai) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isMulai) {
        _tanggalMulai = picked;
      } else {
        _tanggalSelesai = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_jenis == null || _tanggalMulai == null || _tanggalSelesai == null) {
      setState(() => _errorMessage = 'Semua field wajib diisi.');
      return;
    }
    if (_tanggalSelesai!.isBefore(_tanggalMulai!)) {
      setState(
        () => _errorMessage =
            'Tanggal selesai harus sama atau setelah tanggal mulai.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(ijinRepositoryProvider)
          .submitIjin(
            jenis: _jenis!,
            tanggalMulai: _tanggalMulai!,
            tanggalSelesai: _tanggalSelesai!,
            keterangan: _keteranganController.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan ijin berhasil dikirim.')),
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
      appBar: AppBar(title: const Text('Ajukan Ijin')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.containerMargin),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Lengkapi detail di bawah ini untuk mengajukan ijin baru.',
                  style: AppTextStyles.bodyMd,
                ),
                const SizedBox(height: AppSpacing.stackGap),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rentang Tanggal', style: AppTextStyles.labelMd),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _DateField(
                              label: _tanggalMulai == null
                                  ? 'Tanggal Mulai'
                                  : DateFormatter.shortDate(_tanggalMulai!),
                              onTap: () => _pickDate(isMulai: true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.inlineGap),
                          Expanded(
                            child: _DateField(
                              label: _tanggalSelesai == null
                                  ? 'Tanggal Selesai'
                                  : DateFormatter.shortDate(_tanggalSelesai!),
                              onTap: () => _pickDate(isMulai: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.stackGap),
                      Text('Jenis Ijin', style: AppTextStyles.labelMd),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<JenisIjin>(
                        initialValue: _jenis,
                        hint: const Text('Pilih jenis ijin'),
                        items: JenisIjin.values
                            .map(
                              (jenis) => DropdownMenuItem(
                                value: jenis,
                                child: Text(jenis.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _jenis = value),
                        validator: (value) =>
                            value == null ? 'Jenis ijin wajib dipilih' : null,
                      ),
                      const SizedBox(height: AppSpacing.stackGap),
                      Text('Keterangan', style: AppTextStyles.labelMd),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _keteranganController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Jelaskan alasan pengajuan ijin Anda...',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Keterangan wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.stackGap),
                  Text(
                    _errorMessage!,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.stackGap),
                PrimaryButton(
                  label: 'Ajukan Ijin',
                  icon: Icons.send,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: AppColors.slate,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMd,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
