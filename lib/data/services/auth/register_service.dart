import 'dart:async';
import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../models/register_model.dart';

class RegisterService {
  final Dio _dio = Dio();

  Future<Register> signup(
    String firstName,
    String lastName,
    String username,
    String password,
    String email,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'username': username,
          'password': password,
          'email': email,
        },
      );
      final data = response.data['data'] ?? {};
      return Register.fromJson(data);
    } on DioException catch (e) {
      throw Exception("Lỗi đăng ký tài khoản: ${e.message}");
    }
  }
}
