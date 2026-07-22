enum JenisIjin { sakit, cuti, ijin }

extension JenisIjinLabel on JenisIjin {
  String get label {
    switch (this) {
      case JenisIjin.sakit:
        return 'Sakit';
      case JenisIjin.cuti:
        return 'Cuti';
      case JenisIjin.ijin:
        return 'Ijin';
    }
  }

  String get apiValue => name;
}

enum IjinStatus { pending, approved, rejected }

class IjinModel {
  const IjinModel({
    required this.id,
    required this.jenis,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.keterangan,
    required this.status,
  });

  final String id;
  final JenisIjin jenis;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final String keterangan;
  final IjinStatus status;

  // ASUMSI bentuk respons GET /ijin karena kontrak backend belum final.
  // Sesuaikan mapping ini saat field asli sudah tersedia.
  factory IjinModel.fromJson(Map<String, dynamic> json) {
    return IjinModel(
      id: '${json['id'] ?? ''}',
      jenis: _parseJenis(json['jenis'] as String?),
      tanggalMulai: DateTime.parse(json['tanggal_mulai'] as String),
      tanggalSelesai: DateTime.parse(json['tanggal_selesai'] as String),
      keterangan: json['keterangan'] as String? ?? '',
      status: _parseStatus(json['status'] as String?),
    );
  }

  static JenisIjin _parseJenis(String? raw) {
    switch (raw) {
      case 'sakit':
        return JenisIjin.sakit;
      case 'cuti':
        return JenisIjin.cuti;
      default:
        return JenisIjin.ijin;
    }
  }

  static IjinStatus _parseStatus(String? raw) {
    switch (raw) {
      case 'approved':
        return IjinStatus.approved;
      case 'rejected':
        return IjinStatus.rejected;
      default:
        return IjinStatus.pending;
    }
  }
}
