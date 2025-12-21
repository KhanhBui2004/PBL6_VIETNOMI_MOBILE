import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../models/user_model.dart';

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class AuthService {
  final Dio _dio = Dio();

  Future<User> login(String username, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'username': username, 'password': password},
      );

      try {
        final userData = response.data['data'] ?? {};

        final user = User.fromJson({
          'accessToken': userData['token'] ?? '',
          'refreshToken': userData['refreshToken'] ?? '',
          'id': userData['id']?.toString() ?? '',
          'username': userData['username'] ?? '',
          'email': userData['email'] ?? '',
          'firstName': userData['first_name'] ?? '',
          'lastName': userData['last_name'] ?? '',
          'gender': userData['role'] ?? '',
          'image': userData['avatar_url'] ?? '',
        });

        await _secureStorage.write(key: "accessToken", value: user.accessToken);
        await _secureStorage.write(
          key: "refreshToken",
          value: user.refreshToken,
        );
        await _secureStorage.write(
          key: "user",
          value: jsonEncode(user.toJson()),
        );

        return user;
      } catch (e) {
        debugPrint('Lỗi khi xử lý dữ liệu phản hồi: $e');
        debugPrint('Chi tiết response: ${response.data}');
        rethrow;
      }
    } on DioException catch (e) {
      throw Exception("Lỗi đăng nhập: ${e.message}");
    } catch (e) {
      throw Exception("Sai thông tin đăng nhập: ${e.toString()}");
    }
  }

  Future<Map<String, dynamic>> patchProfile(
    String firstName,
    String lastName,
    String username,
    String password,
    String email,
    String avtUrl,
  ) async {
    try {
      final token = await _secureStorage.read(key: 'accessToken');
      final userJson = await _secureStorage.read(key: "user");
      final int userId;
      final user = User.fromJson(jsonDecode(userJson!));
      userId = int.parse(user.id);

      final datarq = {
        'first_name': firstName,
        'last_name': lastName,
        'username': username,
        'email': email,
        'avatar_url': avtUrl,
        'role': "USER",
      };

      if (password.isNotEmpty) {
        datarq['password'] = password;
      }
      final response = await _dio.patch(
        "${ApiEndpoints.profile}/$userId",
        data: datarq,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;

      return {'code': data['code'], 'message': data['message']};
    } on DioException catch (e) {
      throw Exception("Lỗi sửa thông tin tài khoản: ${e.message}");
    }
  }
}
