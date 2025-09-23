import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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

      print('Response data: ${response.data}');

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
      print("API error: ${e.response?.statusCode} - ${e.response?.data}");
      throw Exception("Lỗi network: ${e.message}");
    } catch (e) {
      throw Exception("Lỗi không xác định: ${e.toString()}");
    }
  }
}
