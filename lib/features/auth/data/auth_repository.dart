import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/api/api_endpoints.dart';
import 'package:hadirin_mobile/features/auth/models/user_model.dart';

const String _userStorageKey = 'auth_user';

class AuthRepository {
  AuthRepository({Dio? dio, FlutterSecureStorage? storage})
    : _dio = dio ?? ApiClient.instance.dio,
      _storage = storage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String?;
    final userJson = data['user'] as Map<String, dynamic>?;

    if (token == null || userJson == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        error: 'Format respons login tidak sesuai',
        type: DioExceptionType.badResponse,
      );
    }

    final user = UserModel.fromJson(userJson);
    await _storage.write(key: authTokenStorageKey, value: token);
    await _storage.write(
      key: _userStorageKey,
      value: jsonEncode(user.toJson()),
    );
    return user;
  }

  Future<void> logout() async {
    await _storage.delete(key: authTokenStorageKey);
    await _storage.delete(key: _userStorageKey);
  }

  Future<bool> hasToken() async {
    final token = await _storage.read(key: authTokenStorageKey);
    return token != null && token.isNotEmpty;
  }

  Future<UserModel?> getCachedUser() async {
    final raw = await _storage.read(key: _userStorageKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
