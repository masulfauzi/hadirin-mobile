import 'package:dio/dio.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/api/api_endpoints.dart';
import 'package:hadirin_mobile/core/utils/date_formatter.dart';
import 'package:hadirin_mobile/features/rekap/models/rekap_item_model.dart';

class RekapRepository {
  RekapRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<RekapItemModel>> getRekap(DateTime month) async {
    final response = await _dio.get(
      ApiEndpoints.presensiRekap,
      queryParameters: {'month': DateFormatter.monthKey(month)},
    );
    final data = response.data as List<dynamic>;
    return data
        .map((item) => RekapItemModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
