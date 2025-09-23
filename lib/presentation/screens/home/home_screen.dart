import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';
import 'package:pbl6_vietnomi_mobile/data/models/food_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/ingredient_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/food_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/ingredient_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import '../../../core/widgets/app_navbar.dart';
import '../../../utils/helper.dart';
import '../home/widgets/categoryCard.dart';
import '../home/widgets/mostPopularCard.dart';
import '../home/widgets/recentItemCard.dart';
import '../home/widgets/restaurantCard.dart';
import 'allIncredients_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final IngredientService _ingredientService = IngredientService();
  final FoodService _foodService = FoodService();

  List<Ingredient> _ingredients = [];
  List<Food> _foods = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchIngredients();
    _fetchFoods();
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
      print("Error loading ingredients: $e");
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
      print("Error loading foods: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Good morning Akila!",
                          style: Helper.getTheme(context).headlineMedium,
                        ),
                        Image.asset(Helper.getAssetName("cart.png", "virtual")),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Deilivering to"),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: DropdownButtonHideUnderline(
                      child: SizedBox(
                        width: 250,
                        child: DropdownButton(
                          value: "current location",
                          items: [
                            DropdownMenuItem(
                              value: "current location",
                              child: Text("Current Location"),
                            ),
                          ],
                          icon: Image.asset(
                            Helper.getAssetName(
                              "dropdown_filled.png",
                              "virtual",
                            ),
                          ),
                          style: Helper.getTheme(context).headlineLarge,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  SearchBar(title: "Search Food"),
                  SizedBox(height: 20),

                  const SizedBox(height: 20),
                  // --- Category dynamic ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(left: 20),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                // lấy tối đa 4 item
                                ..._ingredients.take(4).map((ingredient) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: CategoryCard(
                                      image: Image.network(
                                        ingredient.imageUrl,
                                        fit: BoxFit.cover,
                                        width: 100,
                                        height: 100,
                                      ),
                                      name: ingredient.name,
                                    ),
                                  );
                                }),

                                // Nếu có nhiều hơn 4 thì thêm "View all"
                                if (_ingredients.length > 4)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AllIngredientsScreen(),
                                          ),
                                        );
                                      },
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.network(
                                              _ingredients[4]
                                                  .imageUrl, // lấy ảnh của ingredient thứ 5
                                              fit: BoxFit.cover,
                                              width: 100,
                                              height: 100,
                                            ),
                                          ),
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(
                                                0.4,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                  SizedBox(height: 50),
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
                            Navigator.of(
                              context,
                            ).pushReplacementNamed(AppRoutes.allfood);
                          },
                          child: Text("View all"),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  // 🔥 Render 3 RestaurantCard đầu tiên
                  if (_foods.isNotEmpty)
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
                            child: RestaurantCard(
                              image: Image.network(
                                food.imageLink,
                                fit: BoxFit.cover,
                              ),
                              name: food.dishName,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Most Popular",
                          style: Helper.getTheme(context).headlineMedium,
                        ),
                        TextButton(onPressed: () {}, child: Text("View all")),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 250,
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
                            ),
                            name: "Cafe De Bambaa",
                          ),
                          SizedBox(width: 30),
                          MostPopularCard(
                            name: "Burger by Bella",
                            image: Image.asset(
                              Helper.getAssetName("dessert3.jpg", "real"),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Recent Items",
                          style: Helper.getTheme(context).headlineMedium,
                        ),
                        TextButton(onPressed: () {}, child: Text("View all")),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            // Navigator.of(
                            //   context,
                            // ).pushNamed(IndividualItem.routeName);
                          },
                          child: RecentItemCard(
                            image: Image.asset(
                              Helper.getAssetName("pizza3.jpg", "real"),
                              fit: BoxFit.cover,
                            ),
                            name: "Mulberry Pizza by Josh",
                          ),
                        ),
                        RecentItemCard(
                          image: Image.asset(
                            Helper.getAssetName("coffee.jpg", "real"),
                            fit: BoxFit.cover,
                          ),
                          name: "Barita",
                        ),
                        RecentItemCard(
                          image: Image.asset(
                            Helper.getAssetName("pizza.jpg", "real"),
                            fit: BoxFit.cover,
                          ),
                          name: "Pizza Rush Hour",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(bottom: 0, left: 0, child: AppNavbar()),
        ],
      ),
    );
  }
}
