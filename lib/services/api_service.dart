import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/dish_model.dart';

class ApiService {
  static const String baseUrl = 'https://41c0278fb333.ngrok-free.app';
  // 'https://warless-aden-atavistically.ngrok-free.dev'; // Thay đổi URL này

  static Future<Map<String, dynamic>> chatbot({
    required String message,
    dynamic imageFile,
  }) async {
    final uri = Uri.parse('$baseUrl/chat_agent');
    final body = {'message': message};
    final request = http.MultipartRequest('POST', uri);
    if (imageFile != null) {
      // Read file bytes in a platform-agnostic way and attach as MultipartFile.fromBytes
      Uint8List bytes;
      String filename = 'file';
      if (imageFile is XFile) {
        bytes = await imageFile.readAsBytes();
        filename = imageFile.name;
      } else if (imageFile is Uint8List) {
        bytes = imageFile;
      } else {
        // Try to handle objects that have a readAsBytes method (dynamic)
        try {
          final dynamic dyn = imageFile;
          final List<int> b = await dyn.readAsBytes();
          bytes = Uint8List.fromList(b);
          filename = dyn.name ?? filename;
        } catch (_) {
          throw Exception('Unsupported imageFile type for multipart upload');
        }
      }

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );
    }
    request.fields.addAll(body);
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {
        'answer': data['answer'] ?? '',
        'similar_foods': data['similar_foods'] ?? [],
      };
    } else {
      throw Exception('API call failed with status: ${response.statusCode}');
    }
  }

  /// Gọi API để lấy món ăn theo nguyên liệu được detect
  static Future<Map<String, List<DishModel>>> getRecommendationsByIngredients({
    required int userId,
    required List<String> detectedIngredients,
    int topK = 5,
    double alpha = 0.5,
  }) async {
    try {
      // Gửi user_id, top_k, alpha trong query params
      final queryParams = {
        'user_id': userId.toString(),
        'top_k': topK.toString(),
        'alpha': alpha.toString(),
      };

      final uri = Uri.parse(
        '$baseUrl/recommend_by_ingredients',
      ).replace(queryParameters: queryParams);

      print('API URL: $uri'); // Debug log
      print('Detected ingredients in body: $detectedIngredients'); // Debug log

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(detectedIngredients),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parse foods_with_ingredients
        final foodsWithIngredients = <DishModel>[];
        if (data['foods_with_ingredients'] != null) {
          for (var item in data['foods_with_ingredients']) {
            foodsWithIngredients.add(_parseDishFromApi(item));
          }
        }

        // Parse recommendation_foods
        final recommendationFoods = <DishModel>[];
        if (data['recommendation_foods'] != null) {
          for (var item in data['recommendation_foods']) {
            recommendationFoods.add(_parseDishFromApi(item));
          }
        }

        return {
          'foods_with_ingredients': foodsWithIngredients,
          'recommendation_foods': recommendationFoods,
        };
      } else if (response.statusCode == 404) {
        // Ném exception cụ thể cho 404 để giữ dữ liệu cũ
        throw Exception('Resource not found (404)');
      } else {
        throw Exception('API call failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error calling API: $e');
      // Rethrow exception để caller có thể xử lý cụ thể
      rethrow;
    }
  }

  /// Gọi API để lấy món ăn theo hình ảnh tương tự response = requests.post(f"{API_URL}/recommend_by_image", files=files, params=query_params, timeout=30)
  static Future<Map<String, List<dynamic>>> getRecommendationsByImage({
    required dynamic imageFile,
    required int userId,
    int topK = 5,
    double alpha = 0.5,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/recommend_by_image').replace(
        queryParameters: {
          'user_id': userId.toString(),
          'top_k': topK.toString(),
          'alpha': alpha.toString(),
        },
      );

      final request = http.MultipartRequest('POST', uri);

      // prepare bytes for upload similar to chatbot
      if (imageFile != null) {
        Uint8List bytes;
        String filename = 'file';

        if (imageFile is XFile) {
          bytes = await imageFile.readAsBytes();
          filename = imageFile.name;
        } else if (imageFile is Uint8List) {
          bytes = imageFile;
        } else {
          try {
            final dynamic dyn = imageFile;
            final List<int> b = await dyn.readAsBytes();
            bytes = Uint8List.fromList(b);
            filename = dyn.name ?? filename;
          } catch (_) {
            throw Exception('Unsupported imageFile type for multipart upload');
          }
        }

        request.files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: filename),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parse foods_with_ingredients
        final foodsWithIngredients = <DishModel>[];
        if (data['foods_with_ingredients'] != null) {
          for (var item in data['foods_with_ingredients']) {
            foodsWithIngredients.add(_parseDishFromApi(item));
          }
        }

        // Parse recommendation_foods
        final recommendationFoods = <DishModel>[];
        if (data['recommendation_foods'] != null) {
          for (var item in data['recommendation_foods']) {
            recommendationFoods.add(_parseDishFromApi(item));
          }
        }

        final detectionInfo = [];
        if (data['detection_info'] != null) {
          for (var item in data['detection_info']) {
            detectionInfo.add(item['class_vi']);
          }
        }

        return {
          'detection_info': detectionInfo,
          'foods_with_ingredients': foodsWithIngredients,
          'recommendation_foods': recommendationFoods,
        };
      } else if (response.statusCode == 404) {
        // Ném exception cụ thể cho 404 để giữ dữ liệu cũ
        throw Exception('Resource not found (404)');
      } else {
        throw Exception('API call failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error calling API: $e');
      // Rethrow exception để caller có thể xử lý cụ thể
      rethrow;
    }
  }

  /// Parse dữ liệu món ăn từ API response
  static DishModel _parseDishFromApi(Map<String, dynamic> json) {
    return DishModel(
      id: json['id']?.toString() ?? '',
      name: json['dish_name'] ?? '',
      description: json['description'] ?? '',
      ingredients: json['ingredients'] ?? '',
      imageUrl: json['image_link'] ?? '',
      cookingTime: _parseCookingTime(json['cooking_time']),
      servingSize: json['serving_size'] ?? '',
      dishType: json['dish_type'] ?? '',
      calories: _parseToInt(json['calories']),
      protein: _parseToInt(json['protein']),
      fat: _parseToInt(json['fat']),
      fiber: _parseToInt(json['fiber']),
      sugar: _parseToInt(json['sugar']),
      matchingCount: json['matching_count'] ?? 0,
      score: _parseToDouble(json['score']),
      cookingMethod: json['cooking_method'] ?? '',
      dishTags: json['dish_tags'] ?? '',
    );
  }

  /// Parse cooking time từ dynamic sang int
  static int _parseCookingTime(dynamic cookingTime) {
    if (cookingTime == null) return 0;
    if (cookingTime is int) return cookingTime;
    if (cookingTime is String) {
      return int.tryParse(cookingTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    }
    return 0;
  }

  /// Parse số nguyên từ dynamic
  static int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    }
    return 0;
  }

  /// Parse số thực từ dynamic
  static double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}
