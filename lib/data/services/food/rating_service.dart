import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/api_endpoints.dart';

class RatingService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> postRate(
    int userId,
    int foodId,
    int rate,
  ) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.post(
        ApiEndpoints.rating,
        data: {'user_id': userId, 'food_id': foodId, 'rating': rate},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;
      return {'code': data['code'], 'message': data['message']};
    } on DioException catch (e) {
      throw Exception("Lỗi rating: ${e.message}");
    }
  }

  Future<Map<String, dynamic>> patchRate(
    int userId,
    int foodId,
    int rate,
    int rateId,
  ) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.patch(
        "${ApiEndpoints.rating}/$rateId",
        data: {'user_id': userId, 'food_id': foodId, 'rating': rate},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;
      return {'code': data['code'], 'message': data['message']};
    } on DioException catch (e) {
      throw Exception("Lỗi rating: ${e.message}");
    }
  }

  Future<double> getAverRating(int foodId) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.get(
        "${ApiEndpoints.rating}/average",
        queryParameters: {'foodID': foodId},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;
      final avgStr = data['data']['averageRating'];
      final avg = double.tryParse(avgStr.toString()) ?? 0.0;
      return avg;
    } on DioException catch (e) {
      throw Exception("Error get averate rating: ${e.message}");
    }
  }

  Future<Map<String, dynamic>> getRating(int userId, int foodId) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.get(
        "${ApiEndpoints.rating}/user-food",
        queryParameters: {'userID': userId, 'foodID': foodId},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;

      if (data['data'] == null || (data['data'] as List).isEmpty) {
        return {'rating': null, 'rateId': null};
      }

      final first = data['data'][0];
      return {'rating': first['rating'], 'rateId': first['id']};
    } on DioException catch (e) {
      throw Exception("Error get rating: ${e.message}");
    }
  }

  Future<int> getCountRating(int foodId) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.get(
        ApiEndpoints.countrate,
        queryParameters: {'foodID': foodId},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;

      if (data['code'] == 200) {
        return data['data'];
      }

      return -1;
    } on DioException catch (e) {
      throw Exception("Error get count rating: ${e.message}");
    }
  }
}
