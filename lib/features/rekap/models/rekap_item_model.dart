enum RekapStatus { hadir, terlambat, ijin, alpa }

class RekapItemModel {
  const RekapItemModel({
    required this.date,
    required this.status,
    this.clockIn,
    this.clockOut,
    this.keterangan,
  });

  final DateTime date;
  final RekapStatus status;
  final DateTime? clockIn;
  final DateTime? clockOut;
  final String? keterangan;

  // ASUMSI bentuk respons GET /presensi/rekap karena kontrak backend belum
  // final. Sesuaikan mapping ini saat field asli sudah tersedia.
  factory RekapItemModel.fromJson(Map<String, dynamic> json) {
    final date = DateTime.parse(json['date'] as String);
    return RekapItemModel(
      date: date,
      status: _parseStatus(json['status'] as String?),
      clockIn: _combineTime(date, json['clock_in'] as String?),
      clockOut: _combineTime(date, json['clock_out'] as String?),
      keterangan: json['keterangan'] as String? ?? json['location'] as String?,
    );
  }

  static RekapStatus _parseStatus(String? raw) {
    switch (raw) {
      case 'terlambat':
        return RekapStatus.terlambat;
      case 'ijin':
        return RekapStatus.ijin;
      case 'alpa':
        return RekapStatus.alpa;
      default:
        return RekapStatus.hadir;
    }
  }

  static DateTime? _combineTime(DateTime date, String? hhmm) {
    if (hhmm == null || !hhmm.contains(':')) return null;
    final parts = hhmm.split(':');
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
