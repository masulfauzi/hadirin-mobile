enum PresensiStatus { belumMasuk, sudahMasuk, sudahPulang }

class PresensiTodayModel {
  const PresensiTodayModel({required this.status, this.clockIn, this.clockOut});

  final PresensiStatus status;
  final DateTime? clockIn;
  final DateTime? clockOut;

  // ASUMSI bentuk respons GET /presensi/today karena kontrak backend belum
  // final. Sesuaikan mapping ini saat field asli sudah tersedia.
  factory PresensiTodayModel.fromJson(Map<String, dynamic> json) {
    final clockInRaw = json['clock_in_time'] as String?;
    final clockOutRaw = json['clock_out_time'] as String?;
    return PresensiTodayModel(
      status: _parseStatus(json['status'] as String?),
      clockIn: clockInRaw != null ? DateTime.tryParse(clockInRaw) : null,
      clockOut: clockOutRaw != null ? DateTime.tryParse(clockOutRaw) : null,
    );
  }

  static PresensiStatus _parseStatus(String? raw) {
    switch (raw) {
      case 'sudah_masuk':
        return PresensiStatus.sudahMasuk;
      case 'sudah_pulang':
        return PresensiStatus.sudahPulang;
      default:
        return PresensiStatus.belumMasuk;
    }
  }
}
