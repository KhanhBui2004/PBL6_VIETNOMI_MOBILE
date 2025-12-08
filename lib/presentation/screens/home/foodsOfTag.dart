import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/ingredient_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'widgets/buildPagination.dart';

class FoodsOfTagScreen extends StatefulWidget {
  const FoodsOfTagScreen({
    super.key,
    required this.tagId,
    required this.tagName,
  });

  final int tagId;
  final String tagName;

  @override
  State<FoodsOfTagScreen> createState() => _FoodsOfTagScreenState();
}

class _FoodsOfTagScreenState extends State<FoodsOfTagScreen> {
  final IngredientService _ingredientService = IngredientService();

  List<Food> _foods = [];
  int _currentPage = 1;
  int _totalPages = 1;
  String _searchQuery = "";
  bool _isLoading = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods({int page = 1, String? query}) async {
    setState(() => _isLoading = true);

    try {
      final result = await _ingredientService.getFoodsByTagId(
        tagId: widget.tagId,
        page: page,
        limit: 20,
        query: query,
      );

      setState(() {
        _foods = result["foods"];
        _totalPages = result["totalPages"];
        _currentPage = page;
        _searchQuery = query ?? "";
      });
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onSearch(String query) {
    _loadFoods(page: 1, query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Món ăn liên quan đến ${widget.tagName}"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),

      // 📋 Nội dung chính: searchbar + danh sách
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
          SizedBox(height: 10),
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

      // 📌 Pagination cố định ở dưới cùng
      bottomNavigationBar: PaginationWidget(
        currentPage: _currentPage,
        totalPages: _totalPages,
        onPageChanged: (page) => _loadFoods(page: page, query: _searchQuery),
      ),
    );
  }

  Widget _buildDishCard(Food dish) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        // onTap: () => _showDishDetails(dish),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dish image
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

              // Dish info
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

                    // Description
                    Text(
                      dish.description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Additional info row
                    Row(
                      children: [
                        // Cooking time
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

                        // Serving size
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
