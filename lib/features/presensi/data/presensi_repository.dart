import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/api/api_endpoints.dart';
import 'package:hadirin_mobile/features/presensi/models/presensi_model.dart';

class PresensiRepository {
  PresensiRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<PresensiTodayModel> getToday() async {
    final response = await _dio.get(ApiEndpoints.presensiToday);
    return PresensiTodayModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> clockIn({
    required File photo,
    required double latitude,
    required double longitude,
  }) {
    return _submit(
      ApiEndpoints.presensiClockIn,
      photo: photo,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> clockOut({
    required File photo,
    required double latitude,
    required double longitude,
  }) {
    return _submit(
      ApiEndpoints.presensiClockOut,
      photo: photo,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> _submit(
    String path, {
    required File photo,
    required double latitude,
    required double longitude,
  }) async {
    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(photo.path, filename: 'selfie.jpg'),
      'latitude': latitude,
      'longitude': longitude,
    });
    await _dio.post(path, data: formData);
  }
}
