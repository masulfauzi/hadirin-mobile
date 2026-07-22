import 'package:dio/dio.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/api/api_endpoints.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/features/ijin/models/ijin_model.dart';

class IjinRepository {
  IjinRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<IjinModel>> getIjinList() async {
    final response = await _dio.get(ApiEndpoints.ijin);
    final data = response.data as List<dynamic>;
    return data
        .map((item) => IjinModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> submitIjin({
    required JenisIjin jenis,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required String keterangan,
  }) async {
    await _dio.post(
      ApiEndpoints.ijin,
      data: {
        'jenis': jenis.apiValue,
        'tanggal_mulai': DateFormatter.isoDate(tanggalMulai),
        'tanggal_selesai': DateFormatter.isoDate(tanggalSelesai),
        'keterangan': keterangan,
      },
    );
  }
}
