import 'package:flutter/material.dart' hide SearchBar;
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/searchBar.dart';

import 'widgets/customDiamond.dart';
import 'widgets/customTriangle.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Menu",
                        style: Helper.getTheme(context).headlineMedium,
                      ),
                      Image.asset(Helper.getAssetName("cart.png", "virtual")),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                SearchBar(title: "Search Food"),
                SizedBox(height: 20),
                SizedBox(
                  height: Helper.getScreenHeight(context) * 0.6,
                  width: Helper.getScreenWidth(context),
                  child: Stack(
                    children: [
                      Container(
                        height: double.infinity,
                        width: 100,
                        decoration: ShapeDecoration(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(30),
                              bottomRight: Radius.circular(30),
                            ),
                          ),
                          color: AppColors.orange,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MenuCard(
                              imageShape: ClipOval(
                                child: Container(
                                  height: 60,
                                  width: 60,
                                  child: Image.asset(
                                    Helper.getAssetName("western2.jpg", "real"),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              name: "Food",
                              count: "120",
                            ),
                            SizedBox(height: 20),
                            MenuCard(
                              imageShape: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 60,
                                  width: 60,
                                  child: Image.asset(
                                    Helper.getAssetName("coffee2.jpg", "real"),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              name: "Beverage",
                              count: "220",
                            ),
                            SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.dessert);
                              },
                              child: MenuCard(
                                imageShape: ClipPath(
                                  clipper: CustomTriangle(),
                                  child: Container(
                                    height: 70,
                                    width: 70,
                                    child: Image.asset(
                                      Helper.getAssetName(
                                        "dessert.jpg",
                                        "real",
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                name: "Desserts",
                                count: "135",
                              ),
                            ),
                            SizedBox(height: 20),
                            MenuCard(
                              imageShape: ClipPath(
                                clipper: CustomDiamond(),
                                child: Container(
                                  height: 80,
                                  width: 80,
                                  child: Image.asset(
                                    Helper.getAssetName(
                                      "hamburger3.jpg",
                                      "real",
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              name: "Promotions",
                              count: "25",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(bottom: 0, left: 0, child: AppNavbar(menu: true)),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  const MenuCard({
    Key? key,
    required String name,
    required String count,
    required Widget imageShape,
  }) : _name = name,
       _count = count,
       _imageShape = imageShape,
       super(key: key);

  final String _name;
  final String _count;
  final Widget _imageShape;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 80,
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 80),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(50),
              bottomLeft: Radius.circular(50),
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.placeholder,
                offset: Offset(0, 5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _name,
                style: Helper.getTheme(
                  context,
                ).headlineLarge?.copyWith(color: AppColors.primary),
              ),
              SizedBox(height: 5),
              Text("$_count items"),
            ],
          ),
        ),
        SizedBox(
          height: 80,
          child: Align(alignment: Alignment.centerLeft, child: _imageShape),
        ),
        SizedBox(
          height: 80,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              height: 40,
              width: 40,
              decoration: ShapeDecoration(
                shape: CircleBorder(),
                color: Colors.white,
                shadows: [
                  BoxShadow(
                    color: AppColors.placeholder,
                    offset: Offset(0, 2),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Image.asset(
                Helper.getAssetName("next_filled.png", "virtual"),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
