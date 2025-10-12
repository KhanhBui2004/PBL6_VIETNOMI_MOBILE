import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  List<String> _detectedIngredients = [];
  List<DishModel> _foodsWithIngredients = [];
  List<DishModel> _recommendationFoods = [];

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
      final apiResponse =
          await ApiService.getRecommendationsByImage(
        imageFile: _selectedImage!,
        userId: userId,
        topK: 5,
        alpha: 0.5,
      );

      setState(() {
        _foodsWithIngredients =
            apiResponse['foods_with_ingredients'] ?? [];
        _recommendationFoods =
            apiResponse['recommendation_foods'] ?? [];
      });
    } catch (e) {
      print('Error during image analysis: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi phân tích ảnh: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_selectedImage != null)
                Image.file(_selectedImage!)
              else
                Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Text('Chưa có ảnh được chọn'),
                  ),
                ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed:
                    _isLoading || _selectedImage == null ? null : _analyzeImage,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Phân tích ảnh'),
              ),
              const SizedBox(height: 16),
              if (_detectedIngredients.isNotEmpty) ...[
                Text(
                  'Nguyên liệu phát hiện: ${_detectedIngredients.join(', ')}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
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
    );
  }
}