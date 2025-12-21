import 'dart:convert';

import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/ingredient_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/user_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/ingredient_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/rating_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import '../../../core/widgets/app_navbar.dart';
import '../../../utils/helper.dart';
import '../home/widgets/categoryCard.dart';
import '../home/widgets/mostPopularCard.dart';
import 'widgets/foodHomeCard.dart';
import 'allIncredients_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class _HomeScreenState extends State<HomeScreen> {
  final IngredientService _ingredientService = IngredientService();
  final FoodService _foodService = FoodService();
  final RatingService _ratingService = RatingService();

  List<Ingredient> _ingredients = [];
  List<Food> _foods = [];
  List<Food> _myFoods = [];
  User? _user;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchIngredients();
    _fetchFoods();
    _loadUser();
  }

  Future<void> _fetchIngredients() async {
    try {
      final data = await _ingredientService.getAllIngredients(
        page: 1,
        limit: 5,
      );
      setState(() {
        _ingredients = data["ingredients"];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading ingredients: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchFoods() async {
    try {
      final result = await _foodService.getFoods(page: 1, limit: 5);
      setState(() {
        _foods = result["foods"];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading foods: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUser() async {
    final userJson = await _secureStorage.read(key: "user");
    if (userJson != null) {
      final user = User.fromJson(jsonDecode(userJson));
      setState(() {
        _user = user;
        _isLoading = false;
      });
      _fetchMyFoods();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<double> _getAverRating(int foodId) async {
    try {
      final result = await _ratingService.getAverRating(foodId);
      return result;
    } catch (e) {
      debugPrint("Error get Rating $e");
      return 0;
    }
  }

  Future<int> _getCountRating(int foodId) async {
    try {
      final result = await _ratingService.getCountRating(foodId);
      return result;
    } catch (e) {
      debugPrint("Error get Count Rating $e");
      return 0;
    }
  }

  Future<Map<String, dynamic>> _getRatingAndCount(int foodId) async {
    try {
      final rating = await _getAverRating(foodId);
      final count = await _getCountRating(foodId);
      return {'rating': rating, 'count': count};
    } catch (e) {
      debugPrint("Error get rating and count $e");
      return {'rating': 0.0, 'count': 0};
    }
  }

  Future<void> _fetchMyFoods() async {
    try {
      final result = await _foodService.getMyFood(
        page: 1,
        userId: int.parse(_user!.id),
        limit: 5,
      );
      setState(() {
        _myFoods = result['data'];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Lỗi lấy món ăn của tôi: $e");
      setState(() {
        _isLoading = false;
      });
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
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Chào ${_user?.firstName}!",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    SizedBox(width: 10),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      color: Colors.blue,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.patchfood),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTapDown: (_) => setState(() {}),
                  onTapUp: (_) => setState(() {}),
                  onTapCancel: () => setState(() {}),
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.chatbot);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.orange.shade300,
                          Colors.deepOrange.shade400,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.2),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: const Icon(
                            Icons.smart_toy_rounded,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            "Trợ lý ẩm thực AI",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- Category dynamic ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ..._ingredients.take(4).map((ingredient) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.foodsoftag,
                                    arguments: {
                                      'id': ingredient.id,
                                      'name': ingredient.name,
                                    },
                                  ),
                                  child: CategoryCard(
                                    image: Image.network(
                                      ingredient.imageUrl,
                                      fit: BoxFit.cover,
                                      width: 100,
                                      height: 100,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.broken_image,
                                              size: 100,
                                            );
                                          },
                                    ),
                                    name: ingredient.name,
                                  ),
                                ),
                              );
                            }),
                            if (_ingredients.length > 4)
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const AllIngredientsScreen(),
                                      ),
                                    );
                                  },
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          _ingredients[4].imageUrl,
                                          fit: BoxFit.cover,
                                          width: 100,
                                          height: 100,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return const Icon(
                                                  Icons.broken_image,
                                                  size: 100,
                                                );
                                              },
                                        ),
                                      ),
                                      Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.4),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Center(
                                          child: Text(
                                            "Tất cả",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Món ăn",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.allfood);
                      },
                      child: const Text("Tất cả"),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_foods.isNotEmpty)
                Column(
                  children: _foods.take(3).map((food) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 20,
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.detail,
                            arguments: food.id.toString(),
                          );
                        },
                        child: FutureBuilder<Map<String, dynamic>>(
                          future: _getRatingAndCount(food.id), // gọi hàm async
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

                            final rating = snapshot.data?['rating'] ?? 0.0;
                            final count = snapshot.data?['count'] ?? 0;

                            return Foodhomecard(
                              name: food.dishName,
                              image: Image.network(
                                food.imageLink,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const SizedBox(
                                        height: 150,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    },
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    height: 150,
                                    child: Center(
                                      child: Icon(Icons.broken_image, size: 50),
                                    ),
                                  );
                                },
                              ),
                              rating: rating,
                              count: count,
                            );
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Món ăn của tôi",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.allmyfood),
                      child: const Text("Tất cả"),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ..._myFoods.take(5).map((myFood) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.detail,
                                      arguments: myFood.id.toString(),
                                    );
                                  },
                                  child: FutureBuilder<Map<String, dynamic>>(
                                    future: _getRatingAndCount(myFood.id),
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

                                      if (snapshot.hasError) {
                                        return const SizedBox(
                                          height: 150,
                                          child: Center(
                                            child: Icon(
                                              Icons.error,
                                              color: Colors.red,
                                            ),
                                          ),
                                        );
                                      }

                                      final rating =
                                          snapshot.data?['rating'] ?? 0.0;
                                      final count =
                                          snapshot.data?['count'] ?? 0;

                                      return MostPopularCard(
                                        image: Image.network(
                                          myFood.imageLink,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(
                                                    Icons.broken_image,
                                                    size: 100,
                                                  ),
                                        ),
                                        name: myFood.dishName,
                                        rating: rating,
                                        count: count,
                                      );
                                    },
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 30),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
