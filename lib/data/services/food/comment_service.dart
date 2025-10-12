import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/data/models/comment_model.dart';

import '../../../core/constants/api_endpoints.dart';

class CommentService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> postComment(
    int userId,
    int foodId,
    String content,
  ) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.post(
        ApiEndpoints.comment,
        data: {'user_id': userId, 'food_id': foodId, 'content': content},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
      final data = response.data;
      print("postComment: $data");
      return {'code': data['code'], 'message': data['message']};
    } on DioException catch (e) {
      throw Exception("Lỗi comment: ${e.message}");
    }
  }

  // Future<Map<String, dynamic>> getFoodComment({
  //   required int foodId,
  //   int page = 1,
  //   int limit = 10,
  // }) async {
  //   try {
  //     final token = await _secureStorage.read(key: "accessToken");
  //     final response = await _dio.get(
  //       "${ApiEndpoints.comment}/food",
  //       queryParameters: {'foodId': foodId, 'limit': limit, 'page': page},
  //       options: Options(headers: {"Authorization": "Bearer $token"}),
  //     );
  //     print('Response comment data: ${response.data}');

  //     // ✅ kiểm tra code từ server
  //     if (response.data['code'] != 200) {
  //       throw Exception("Server error: ${response.data['message']}");
  //     }

  //     // try {
  //     final List<dynamic> commentList = (response.data['data'] as List)
  //         .map((json) => Comment.fromJson(json))
  //         .toList();

  //     final int totalPages = response.data['pagination']?['totalPages'] ?? 1;

  //     return {"comments": commentList, "totalPages": totalPages};
  //     // } catch (e) {
  //     //   throw Exception(
  //     //     "Lỗi khi lấy danh sách comment: ${response.statusCode}",
  //     //   );
  //     // }
  //   } on DioException catch (e) {
  //     throw Exception("Lỗi comment: ${e.message}");
  //   }
  // }
  Future<Map<String, dynamic>> getFoodComment({
    required int foodId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final token = await _secureStorage.read(key: "accessToken");
      final response = await _dio.get(
        "${ApiEndpoints.comment}/food",
        queryParameters: {'foodID': foodId, 'limit': limit, 'page': page},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      print('Response data: ${response.data}');

      // ✅ kiểm tra code trả về từ server
      if (response.data['code'] != 200 || response.data['data'] == null) {
        return {"comments": <Comment>[], "totalPages": 1};
      }

      final List<Comment> commentList = (response.data['data'] as List)
          .map((json) => Comment.fromJson(json))
          .toList();

      final int totalPages = response.data['pagination']?['totalPages'] ?? 1;

      return {"comments": commentList, "totalPages": totalPages};
    } on DioException catch (e) {
      throw Exception("Lỗi khi gọi API comment: ${e.message}");
    } catch (e) {
      throw Exception("Lỗi không xác định khi lấy comments: $e");
    }
  }
}
