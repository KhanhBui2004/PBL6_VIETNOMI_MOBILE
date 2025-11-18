import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../models/ingredient_model.dart';

class IngredientService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> getAllIngredients({
    int page = 1,
    int limit = 30,
    String? query,
  }) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");

      final response = await _dio.get(
        ApiEndpoints.ingredient,
        queryParameters: {'limit': limit, 'page': page},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint('Response data: ${response.data}');

      try {
        final List<dynamic> ingredientList = (response.data['data'] as List)
            .map((json) => Ingredient.fromJson(json))
            .toList();

        final int totalPages = response.data['pagination']?['totalPages'] ?? 1;

        return {"ingredients": ingredientList, "totalPages": totalPages};
      } catch (e) {
        throw Exception(
          "Lỗi khi lấy danh sách ingredient: ${response.statusCode}",
        );
      }
    } on DioException catch (e) {
      debugPrint("API error: ${e.response?.statusCode} - ${e.response?.data}");
      throw Exception("Lỗi network: ${e.message}");
    } catch (e) {
      throw Exception("Lỗi không xác định: ${e.toString()}");
    }
  }

  Future<List<Tag>> getTagsByFoodId(String foodId) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");

      final response = await _dio.get(
        "${ApiEndpoints.foodtag}/food/$foodId",
        // queryParameters: {'id': foodId},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final data = response.data;
      debugPrint("getTagsByFoodId response: $data");

      if (data['code'] == 200 && data['data'] != null) {
        final List<dynamic> list = data['data'];

        // Trả về danh sách TagModel
        return list.map((item) => Tag.fromJson(item['tag'])).toList();
      } else {
        throw Exception("Invalid response: ${data['message']}");
      }
    } on DioException catch (e) {
      throw Exception("Error fetching tags: ${e.message}");
    }
  }

  Future<Map<String, dynamic>> getFoodsByTagId({
    required int tagId,
    int page = 1,
    int limit = 20,
    String? query,
  }) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");

      final response = await _dio.get(
        "${ApiEndpoints.foodtag}/tag/$tagId",
        queryParameters: {
          'limit': 20,
          'page': 1,
          if (query != null && query.isNotEmpty) "keyWord": query,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final data = response.data;
      final List<Food> foods = (data['data'] as List)
          .map((json) => Food.fromJson(json))
          .toList();

      final int totalPages = data['pagination']?['totalPages'] ?? 1;

      return {"foods": foods, "totalPages": totalPages};
    } on DioException catch (e) {
      throw Exception("Error fetching foods: ${e.message}");
    }
  }
}
