class ApiEndpoints {
  ApiEndpoints._();

  /// Ganti hanya baris ini jika base URL backend berubah.
  static const String baseUrl = 'https://api.hadirin.example.com';

  static const String login = '/api/login';
  static const String presensiToday = '/api/presensi/today';
  static const String presensiClockIn = '/api/presensi/clock-in';
  static const String presensiClockOut = '/api/presensi/clock-out';
  static const String presensiRekap = '/api/presensi/rekap';
  static const String ijin = '/api/ijin';
}
