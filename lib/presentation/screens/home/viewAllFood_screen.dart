import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'widgets/buildPagination.dart';
import 'widgets/recentItemCard.dart';

class ViewAllFoodScreen extends StatefulWidget {
  const ViewAllFoodScreen({Key? key}) : super(key: key);

  @override
  State<ViewAllFoodScreen> createState() => _ViewAllFoodScreenState();
}

class _ViewAllFoodScreenState extends State<ViewAllFoodScreen> {
  final FoodService _foodService = FoodService();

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
      final result = await _foodService.getFoods(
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
      print("Error: $e");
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
        title: const Text("All Foods"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Navigator.of(context).pushReplacementNamed(AppRoutes.home);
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
              title: "Search food...",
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
                          child: RecentItemCard(
                            name: food.dishName,
                            image: Image.network(
                              food.imageLink ?? "",
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, size: 80),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // 📌 Pagination cố định ở dưới cùng
      // bottomNavigationBar: _buildPagination(),
      bottomNavigationBar: PaginationWidget(
        currentPage: _currentPage,
        totalPages: _totalPages,
        onPageChanged: (page) => _loadFoods(page: page, query: _searchQuery),
      ),
    );
  }
}
