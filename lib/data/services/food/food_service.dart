import 'package:dio/dio.dart';
import '../../models/food_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/constants/api_endpoints.dart';

class FoodService {
  final Dio _dio = Dio();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> getFoods({
    int page = 1,
    int limit = 20,
    String? query,
  }) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");

      final response = await _dio.get(
        ApiEndpoints.food, // ví dụ: "/foods"
        queryParameters: {
          "limit": limit,
          "page": page,
          if (query != null && query.isNotEmpty) "keyWord": query,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final data = response.data;
      final List<Food> foods = (data['data'] as List)
          .map((json) => Food.fromJson(json))
          .toList();

      // Lấy tổng số trang từ pagination
      final int totalPages = data['pagination']?['totalPages'] ?? 1;

      return {"foods": foods, "totalPages": totalPages};
    } catch (e) {
      throw Exception("Lỗi tải danh sách món ăn: $e");
    }
  }
}
