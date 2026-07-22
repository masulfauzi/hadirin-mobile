import 'package:dio/dio.dart';

/// Menerjemahkan error dari API (Dio) menjadi pesan ramah pengguna
/// berbahasa Indonesia, agar UI tidak menampilkan pesan mentah Dio.
String translateApiError(Object error) {
  if (error is! DioException) {
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return 'Koneksi ke server terlalu lama. Periksa koneksi internet Anda dan coba lagi.';
    case DioExceptionType.connectionError:
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    case DioExceptionType.cancel:
      return 'Permintaan dibatalkan.';
    case DioExceptionType.badResponse:
      return _translateStatusCode(error.response?.statusCode);
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

String _translateStatusCode(int? statusCode) {
  switch (statusCode) {
    case 400:
    case 422:
      return 'Data yang dikirim tidak valid. Periksa kembali isian Anda.';
    case 401:
      return 'Sesi Anda telah berakhir. Silakan masuk kembali.';
    case 403:
      return 'Anda tidak memiliki akses untuk melakukan ini.';
    case 404:
      return 'Data tidak ditemukan.';
    default:
      if (statusCode != null && statusCode >= 500) {
        return 'Terjadi kesalahan pada server. Silakan coba lagi nanti.';
      }
      return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
