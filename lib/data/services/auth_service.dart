import 'dart:async';
import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../models/user_model.dart';

class AuthService {
  final Dio _dio = Dio();

  Future<User> login(String username, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'username': username,
          'password': password,
        },
      );
      print('Response data: ${response.data}');
      
      try {
        return User.fromJson({
          'accessToken': response.data['token'] ?? '',
          'refreshToken': response.data['refreshToken'] ?? '',
          'id': response.data['id']?.toString() ?? '',
          'username': response.data['username'] ?? '',
          'email': response.data['email'] ?? '',
          'firstName': response.data['firstName'] ?? '',
          'lastName': response.data['lastName'] ?? '',
          'gender': response.data['gender'] ?? '',
          'image': response.data['image'] ?? '',
        });
      } catch (e) {
        print('Lỗi khi xử lý dữ liệu phản hồi: $e');
        print('Chi tiết response: ${response.data}');
        rethrow;
      }
    } on DioException catch (e) {
      throw Exception("Lỗi đăng nhập: ${e.message}");
    } catch (e) {
      throw Exception("Sai thông tin đăng nhập: ${e.toString()}");
    }
  }
}
