import 'dart:convert';

import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/user_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'widgets/buildPagination.dart';

class ViewAllMyFoodScreen extends StatefulWidget {
  const ViewAllMyFoodScreen({super.key});

  @override
  State<ViewAllMyFoodScreen> createState() => _ViewAllFoodScreenState();
}

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class _ViewAllFoodScreenState extends State<ViewAllMyFoodScreen> {
  final FoodService _foodService = FoodService();

  List<Food> _foods = [];
  int _currentPage = 1;
  int _totalPages = 1;
  String _searchQuery = "";
  bool _isLoading = false;
  int userId = 1;

  final TextEditingController _searchController = TextEditingController();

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
        userId = int.parse(user.id);
        _isLoading = false;
      });
      _fetchMyFoods();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMyFoods({int page = 1, String? query}) async {
    try {
      final result = await _foodService.getMyFood(
        page: page,
        userId: userId,
        limit: 5,
      );
      setState(() {
        _foods = result['data'];
        _totalPages = result['totalPages'];
        _currentPage = page;
        _searchQuery = query ?? "";
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Lỗi lấy món ăn của tôi: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onSearch(String query) {
    _fetchMyFoods(page: 1, query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Món ăn của tôi"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: SearchBar(
              title: "Tìm kiếm",
              onChanged: _onSearch,
              controller: _searchController,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _foods.isEmpty
                ? const Center(child: Text("Không có món ăn nào"))
                : ListView.builder(
                    itemCount: _foods.length,
                    itemBuilder: (context, index) {
                      final food = _foods[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.detail,
                              arguments: food.id.toString(),
                            );
                          },
                          child: _buildDishCard(food),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: PaginationWidget(
        currentPage: _currentPage,
        totalPages: _totalPages,
        onPageChanged: (page) => _fetchMyFoods(page: page, query: _searchQuery),
      ),
    );
  }

  Widget _buildDishCard(Food dish) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[200],
                  child: dish.imageLink.isNotEmpty
                      ? Image.network(
                          dish.imageLink,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.restaurant,
                              color: Colors.grey[400],
                              size: 32,
                            );
                          },
                        )
                      : Icon(
                          Icons.restaurant,
                          color: Colors.grey[400],
                          size: 32,
                        ),
                ),
              ),

              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dish name
                    Text(
                      dish.dishName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      dish.description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                       
                        ...[
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${dish.cookingTime}p',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],

                        ...[
                          Icon(Icons.people, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            dish.servingSize,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
