import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbl6_vietnomi_mobile/presentation/widgets/dishList_widget.dart';
import '../../models/model_type.dart';
import '../../models/slider_type.dart';
import '../../models/dish_model.dart';
import '../../services/model_manager.dart';
import '../../services/dish_service.dart';
import '../../services/api_service.dart';
import '../widgets/dual_dish_list_widget.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';

class ImgInferenceScreen extends StatefulWidget {
  const ImgInferenceScreen({super.key});

  @override
  State<ImgInferenceScreen> createState() => _ImgInferenceScreenState();
}

// Giao diện này sẽ cho người dùng chọn ảnh từ thư viện hoặc chụp ảnh mới
// Sau đó hiển thị ảnh đã chọn và nút "Phân tích ảnh" để call api getRecommendationsByImage chứ không phân tích ảnh ở giao diện
class _ImgInferenceScreenState extends State<ImgInferenceScreen> {
  File? _selectedImage;
  bool _isLoading = false;
  List<dynamic> _detectedIngredients = [];
  List<dynamic> _foodsWithIngredients = [];
  List<dynamic> _recommendationFoods = [];
  bool _isDishLoading = false;

  final ModelManager _modelManager = ModelManager();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _detectedIngredients = [];
        _foodsWithIngredients = [];
        _recommendationFoods = [];
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isLoading = true;
      _detectedIngredients = [];
      _foodsWithIngredients = [];
      _recommendationFoods = [];
    });

    try {
      final userId = 1;
      final apiResponse = await ApiService.getRecommendationsByImage(
        imageFile: _selectedImage!,
        userId: userId,
        topK: 5,
        alpha: 0.5,
      );

      setState(() {
        _detectedIngredients = apiResponse['detection_info'] ?? [];
        _foodsWithIngredients = apiResponse['foods_with_ingredients'] ?? [];
        _recommendationFoods = apiResponse['recommendation_foods'] ?? [];
      });
    } catch (e) {
      print('Error during image analysis: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi phân tích ảnh: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          // SingleChildScrollView(
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_selectedImage != null)
                    Image.file(_selectedImage!, height: 150)
                  else
                    Container(
                      height: 150,
                      color: Colors.grey[300],
                      child: const Center(child: Text('Chưa có ảnh được chọn')),
                    ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Chọn từ thư viện'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Chụp ảnh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ElevatedButton(
                    onPressed: _isLoading || _selectedImage == null
                        ? null
                        : _analyzeImage,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Phân tích ảnh'),
                  ),
                  const SizedBox(height: 16),
                  if (_detectedIngredients.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        border: Border(
                          top: BorderSide(color: Colors.grey[300]!, width: 1),
                          bottom: BorderSide(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.visibility,
                                color: Colors.blue[700],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Nguyên liệu đã phát hiện',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _detectedIngredients.map((ingredient) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue[100],
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.blue[300]!),
                                ),
                                child: Text(
                                  ingredient,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue[800],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (!_isLoading &&
                      _selectedImage != null &&
                      _detectedIngredients.isEmpty)
                    const Text(
                      'Không phát hiện nguyên liệu nào từ ảnh.',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
          ),

          //list suggested dish
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          color: Colors.orange[700],
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Suggested Dishes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (_detectedIngredients.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green[300]!),
                            ),
                            child: Text(
                              '${_detectedIngredients.length} ingredients',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Dish list
                  Expanded(
                    child: DishListWidget(
                      foodsWithIngredients: _foodsWithIngredients,
                      recommendationFoods: _recommendationFoods,
                      detectedIngredients: _detectedIngredients,
                      isLoading: _isDishLoading,
                      onDishTap: (id) => Navigator.pushNamed(
                        context,
                        AppRoutes.detail,
                        arguments: id,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
