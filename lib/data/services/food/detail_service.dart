import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/data/models/foodDetail_model.dart';

import '../../../core/constants/api_endpoints.dart';

class FoodDetailService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Detail> getFoodDetail(String id) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");

      final response = await _dio.get(
        "${ApiEndpoints.food}/$id",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      print('Response data: ${response.data}');

      try {
        final data = response.data;

        final foodDetail = Detail.fromJson({
          'id': data['data']['id'],
          'dishName': data['data']['dish_name'] ?? '',
          'description': data['data']['description'] ?? '',
          'type': data['data']['dish_type'] ?? '',
          'servingSize': data['data']['serving_size'] ?? '',
          'cookingTime': data['data']['cooking_time'] ?? '',
          'ingredients': data['data']['ingredients'] ?? '',
          'cookingMethod': data['data']['cooking_method'] ?? '',
          'calo': data['data']['calories'] ?? 0,
          'fat': data['data']['fat'] ?? 0,
          'fiber': data['data']['fiber'] ?? 0,
          'sugar': data['data']['sugar'] ?? 0,
          'protein': data['data']['protein'] ?? 0,
          'imgUrl': data['data']['image_link'] ?? '',
          'createAt': data['data']['createAt'] ?? '',
          'updateAt': data['data']['updateAt'] ?? '',
          'deleteAt': data['data']['deleteAt'] ?? '',
        });

        return foodDetail;
      } catch (e) {
        throw Exception("Lỗi khi lấy thông tin món ăn: ${response.statusCode}");
      }
    } on DioException catch (e) {
      print("API error: ${e.response?.statusCode} - ${e.response?.data}");
      throw Exception("Lỗi network: ${e.message}");
    } catch (e) {
      throw Exception("Lỗi không xác định: ${e.toString()}");
    }
  }
}
