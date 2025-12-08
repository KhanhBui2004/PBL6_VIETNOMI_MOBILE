import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/ingredient_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/widgets/recentItemCard.dart';

import '../../../data/models/ingredient_model.dart';
import 'widgets/buildPagination.dart';

class AllIngredientsScreen extends StatefulWidget {
  const AllIngredientsScreen({super.key});

  @override
  State<AllIngredientsScreen> createState() => _ViewAllIngredientScreenState();
}

class _ViewAllIngredientScreenState extends State<AllIngredientsScreen> {
  final IngredientService _ingredientService = IngredientService();

  List<Ingredient> _ingredients = [];
  int _currentPage = 1;
  int _totalPages = 1;
  String _searchQuery = "";
  bool _isLoading = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  Future<void> _loadIngredients({int page = 1, String? query}) async {
    setState(() => _isLoading = true);

    try {
      final result = await _ingredientService.getAllIngredients(
        page: page,
        limit: 30,
        query: query,
      );

      setState(() {
        _ingredients = result["ingredients"];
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
    _loadIngredients(page: 1, query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nguyên liệu"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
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
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = _ingredients[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.foodsoftag,
                            arguments: {
                              'id': ingredient.id,
                              'name': ingredient.name,
                            },
                          ),
                          child: RecentItemCard(
                            name: ingredient.name,
                            image: Image.network(
                              ingredient.imageUrl,
                              fit: BoxFit.cover,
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
        onPageChanged: (page) =>
            _loadIngredients(page: page, query: _searchQuery),
      ),
    );
  }
}
