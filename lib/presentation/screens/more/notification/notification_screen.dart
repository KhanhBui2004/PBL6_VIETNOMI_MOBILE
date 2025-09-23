import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';

import '../widgets/notiCard.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: Icon(Icons.arrow_back_ios_rounded),
                      ),
                      Expanded(
                        child: Text(
                          "Notifications",
                          style: Helper.getTheme(context).headlineMedium,
                        ),
                      ),
                      Image.asset(Helper.getAssetName("cart.png", "virtual")),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                NotiCard(title: "Your order has been picked up", time: "Now"),
                NotiCard(
                  title: "Your order has been delivered",
                  time: "1 h ago",
                  color: AppColors.placeholderBg,
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "3 h ago",
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "5 h ago",
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "05 Sep 2020",
                  color: AppColors.placeholderBg,
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "12 Aug 2020",
                  color: AppColors.placeholderBg,
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "20 Jul 2020",
                ),
                NotiCard(
                  title: "Lorem ipsum dolor sit amet, consectetur",
                  time: "12 Jul 2020",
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
