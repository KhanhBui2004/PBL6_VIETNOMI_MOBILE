import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';

import 'widgets/dessertCard.dart';

class DessertScreen extends StatelessWidget {
  const DessertScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: Row(
                            children: [
                              Text(
                                "Desserts",
                                style: Helper.getTheme(context).headlineMedium,
                              ),
                            ],
                          ),
                        ),
                        Image.asset(Helper.getAssetName("cart.png", "virtual")),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  SearchBar(title: "Search Food"),
                  SizedBox(height: 15),
                  DessertCard(
                    image: Image.asset(
                      Helper.getAssetName("apple_pie.jpg", "real"),
                      fit: BoxFit.cover,
                    ),
                    name: "French Apple Pie",
                    shop: "Minute by tuk tuk",
                    rating: "4.9",
                  ),
                  SizedBox(height: 5),
                  DessertCard(
                    image: Image.asset(
                      Helper.getAssetName("dessert2.jpg", "real"),
                      fit: BoxFit.cover,
                    ),
                    name: "Dark Chocolate Cake",
                    shop: "Cakes by Tella",
                    rating: "4.7",
                  ),
                  SizedBox(height: 5),
                  DessertCard(
                    image: Image.asset(
                      Helper.getAssetName("dessert4.jpg", "real"),
                      fit: BoxFit.cover,
                    ),
                    name: "Street Shake",
                    shop: "Cafe Racer",
                    rating: "4.9",
                  ),
                  SizedBox(height: 5),
                  DessertCard(
                    image: Image.asset(
                      Helper.getAssetName("dessert5.jpg", "real"),
                      fit: BoxFit.cover,
                    ),
                    name: "Fudgy Chewy Brownies",
                    shop: "Minute by tuk tuk",
                    rating: "4.9",
                  ),
                  SizedBox(height: 100),
                ],
              ),
            ),
          ),
          Positioned(bottom: 0, left: 0, child: AppNavbar(menu: true)),
        ],
      ),
    );
  }
}
