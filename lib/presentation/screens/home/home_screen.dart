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
import '../home/widgets/recentItemCard.dart';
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
    } else {
      setState(() => _isLoading = false);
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
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Hello ${_user?.firstName}!",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    SizedBox(width: 10),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SearchBar(title: "Search Food"),
              const SizedBox(height: 20),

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
                                child: CategoryCard(
                                  image: Image.network(
                                    ingredient.imageUrl ?? "",
                                    fit: BoxFit.cover,
                                    width: 100,
                                    height: 100,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.broken_image,
                                        size: 100,
                                      );
                                    },
                                  ),
                                  name: ingredient.name,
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
                                          _ingredients[4].imageUrl ?? "",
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
                                            "View All",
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
                      "Foods",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.allfood);
                      },
                      child: const Text("View all"),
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
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.detail,
                            arguments: food.id.toString(),
                          );
                        },
                        child: FutureBuilder<double>(
                          future: _getAverRating(food.id), // gọi hàm async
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
                            return Foodhomecard(
                              name: food.dishName,
                              image: Image.network(
                                food.imageLink ?? "",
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
                      "My foods",
                      style: Helper.getTheme(context).headlineMedium,
                    ),
                    TextButton(onPressed: () {}, child: const Text("View all")),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                // height: 250,
                width: double.infinity,
                padding: const EdgeInsets.only(left: 20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      MostPopularCard(
                        image: Image.asset(
                          Helper.getAssetName("pizza4.jpg", "real"),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image, size: 100),
                        ),
                        name: "Cafe De Bambaa",
                      ),
                      const SizedBox(width: 30),
                      MostPopularCard(
                        name: "Burger by Bella",
                        image: Image.asset(
                          Helper.getAssetName("dessert3.jpg", "real"),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image, size: 100),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // const SizedBox(height: 20),
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 20),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       Text(
              //         "Recent Items",
              //         style: Helper.getTheme(context).headlineMedium,
              //       ),
              //       TextButton(onPressed: () {}, child: const Text("View all")),
              //     ],
              //   ),
              // ),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 20),
              //   child: Column(
              //     children: [
              //       GestureDetector(
              //         onTap: () {},
              //         child: RecentItemCard(
              //           image: Image.asset(
              //             Helper.getAssetName("pizza3.jpg", "real"),
              //             fit: BoxFit.cover,
              //             errorBuilder: (context, error, stackTrace) =>
              //                 const Icon(Icons.image, size: 100),
              //           ),
              //           name: "Mulberry Pizza by Josh",
              //         ),
              //       ),
              //       RecentItemCard(
              //         image: Image.asset(
              //           Helper.getAssetName("coffee.jpg", "real"),
              //           fit: BoxFit.cover,
              //           errorBuilder: (context, error, stackTrace) =>
              //               const Icon(Icons.image, size: 100),
              //         ),
              //         name: "Barita",
              //       ),
              //       RecentItemCard(
              //         image: Image.asset(
              //           Helper.getAssetName("pizza.jpg", "real"),
              //           fit: BoxFit.cover,
              //           errorBuilder: (context, error, stackTrace) =>
              //               const Icon(Icons.image, size: 100),
              //         ),
              //         name: "Pizza Rush Hour",
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
