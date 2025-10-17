import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/rating_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/widgets/buildPagination.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final FoodService _foodService = FoodService();
  final RatingService _ratingService = RatingService();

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
      final result = await _foodService.getFavoriteFoods(
        page: page,
        query: query,
      );

      setState(() {
        _foods = result["data"];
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
    if (query.isEmpty) {
      _loadFoods();
    } else {
      _loadFoods(page: 1, query: query);
    }
  }

  Future<double> _getAverRating(int foodId) async {
    try {
      final result = await _ratingService.getAverRating(foodId);
      return result;
    } catch (e) {
      print("Error get Rating $e");
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppNavbar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      "Món ăn yêu thích",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: SearchBar(
                  title: "Tìm kiếm",
                  onChanged: _onSearch,
                  controller: _searchController,
                ),
              ),
              const SizedBox(height: 10),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_foods.isNotEmpty)
                Column(
                  children: [
                    // Spread list of food widgets into the children list
                    ..._foods.map((food) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.detail,
                              arguments: food.id.toString(),
                            ).then(
                              (_) => _loadFoods(
                                page: _currentPage,
                                query: _searchQuery,
                              ),
                            );
                          },
                          child: FutureBuilder<double>(
                            future: _getAverRating(food.id),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const SizedBox(
                                  height: 150,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              final rating = snapshot.data ?? 0.0;
                              return _buildDishCard(food);
                            },
                          ),
                        ),
                      );
                    }).toList(),

                    // Conditional pagination (inside the same list)
                    if (_totalPages > 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: PaginationWidget(
                          currentPage: _currentPage,
                          totalPages: _totalPages,
                          onPageChanged: (page) =>
                              _loadFoods(page: page, query: _searchQuery),
                        ),
                      ),
                  ],
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text("Không có món ăn yêu thích nào")),
                ),
            ],
          ),
        ),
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
