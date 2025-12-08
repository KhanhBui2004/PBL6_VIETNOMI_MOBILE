import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/data/models/user_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';

class CreatefoodScreen extends StatefulWidget {
  const CreatefoodScreen({super.key});

  @override
  State<CreatefoodScreen> createState() => _CreateFoodScreenState();
}

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class _CreateFoodScreenState extends State<CreatefoodScreen> {
  User? _user;
  bool _isLoading = true;

  FoodService profile = new FoodService();

  final TextEditingController _dishNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dishTypeController = TextEditingController();
  final TextEditingController _servingSizeController = TextEditingController();
  final TextEditingController _CookingTimeController = TextEditingController();
  final TextEditingController _ingredientController = TextEditingController();
  final TextEditingController _cookingMethodController =
      TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _fiberController = TextEditingController();
  final TextEditingController _sugarController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _imageLinkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userJson = await _secureStorage.read(key: "user");
    if (userJson != null) {
      final user = User.fromJson(jsonDecode(userJson));
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _patchFood() async {
    if (_dishNameController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _dishTypeController.text.isEmpty ||
        _servingSizeController.text.isEmpty ||
        _CookingTimeController.text.isEmpty ||
        _ingredientController.text.isEmpty ||
        _cookingMethodController.text.isEmpty ||
        _caloriesController.text.isEmpty ||
        _fatController.text.isEmpty ||
        _fiberController.text.isEmpty ||
        _sugarController.text.isEmpty ||
        _proteinController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập đầy đủ thông tin món ăn"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      final result = await profile.patchFood(
        id: int.parse(
          _user!.id,
        ), // 🔸 Tùy API — nếu là update món ăn có sẵn thì thay ID cụ thể
        dishName: _dishNameController.text.trim(),
        description: _descriptionController.text.trim(),
        dishType: _dishTypeController.text.trim(),
        servingSize: _servingSizeController.text.trim(),
        cookingTime: _CookingTimeController.text.trim(),
        ingredients: _ingredientController.text.trim(),
        cookingMethod: _cookingMethodController.text.trim(),
        calories: int.tryParse(_caloriesController.text.trim()) ?? 0,
        fat: int.tryParse(_fatController.text.trim()) ?? 0,
        fiber: int.tryParse(_fiberController.text.trim()) ?? 0,
        sugar: int.tryParse(_sugarController.text.trim()) ?? 0,
        protein: int.tryParse(_proteinController.text.trim()) ?? 0,
        imageLink: _imageLinkController.text.trim(),
      );

      Navigator.of(context).pop(); // ẩn loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? "Cập nhật món ăn thành công"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      _dishNameController.clear();
      _descriptionController.clear();
      _dishTypeController.clear();
      _servingSizeController.clear();
      _CookingTimeController.clear();
      _ingredientController.clear();
      _cookingMethodController.clear();
      _caloriesController.clear();
      _fatController.clear();
      _fiberController.clear();
      _sugarController.clear();
      _proteinController.clear();
      _imageLinkController.clear();
    } catch (e) {
      Navigator.of(context).pop(); // ẩn loading nếu lỗi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lỗi khi cập nhật món ăn: $e"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Món ăn mới"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: Container(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tạo món ăn",
                        style: Helper.getTheme(context).headlineMedium,
                      ),
                      SizedBox(width: 10),
                    ],
                  ),

                  SizedBox(height: 10),
                  CustomFormImput(
                    label: "Tên món ăn",
                    controller: _dishNameController,
                    key: const Key('name'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Mô tả",
                    controller: _descriptionController,
                    key: const Key('description'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Loại món ăn",
                    controller: _dishTypeController,
                    key: const Key('type'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Khẩu phần",
                    controller: _servingSizeController,
                    key: const Key('size'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Thời gian nấu",
                    controller: _CookingTimeController,
                    key: const Key('cook'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Nguyên liệu",
                    controller: _ingredientController,
                    key: const Key('ingredient'),
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Công thức",
                    controller: _cookingMethodController,
                    key: const Key('method'),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomFormImput(
                          label: "Lượng calo",
                          controller: _caloriesController,
                          key: const Key('calo'),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: CustomFormImput(
                          label: "Chất béo",
                          controller: _fatController,
                          key: const Key('fat'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomFormImput(
                          label: "Chất xơ",
                          controller: _fiberController,
                          key: const Key('fiber'),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: CustomFormImput(
                          label: "Đường",
                          controller: _sugarController,
                          key: const Key('sugar'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomFormImput(
                          label: "Chất đạm",
                          controller: _proteinController,
                          key: const Key('protein'),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: CustomFormImput(
                          label: "Link hình ảnh",
                          controller: _imageLinkController,
                          key: const Key('image'),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _patchFood(),
                      child: Text("Lưu"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppNavbar(profile: true),
    );
  }
}

class CustomFormImput extends StatelessWidget {
  const CustomFormImput({
    super.key,
    required String label,
    // required String value,
    this.controller,
    bool isPassword = false,
  }) : _label = label,
       //  _value = value,
       _isPassword = isPassword;

  final String _label;
  // final String _value;
  final bool _isPassword;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.only(left: 40),
      decoration: ShapeDecoration(
        shape: StadiumBorder(),
        color: AppColors.placeholderBg,
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: _label,
          contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
        ),
        obscureText: _isPassword,
        style: TextStyle(fontSize: 14),
      ),
    );
  }
}
