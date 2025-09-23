import 'package:flutter/material.dart';
import 'about/about_screen.dart';
import 'inbox/inbox_screen.dart';
import 'myorder/myOrder_screen.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'widgets/moreCard.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Container(
              height: Helper.getScreenHeight(context),
              width: Helper.getScreenWidth(context),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "More",
                          style: Helper.getTheme(context).headlineMedium,
                        ),
                        Image.asset(Helper.getAssetName("cart.png", "virtual")),
                      ],
                    ),
                    SizedBox(height: 20),
                    MoreCard(
                      image: Image.asset(
                        Helper.getAssetName("income.png", "virtual"),
                      ),
                      name: "Payment Details",
                      handler: () {
                        Navigator.of(context).pushNamed(AppRoutes.payment);
                      },
                    ),
                    SizedBox(height: 10),
                    MoreCard(
                      image: Image.asset(
                        Helper.getAssetName("shopping_bag.png", "virtual"),
                      ),
                      name: "My Orders",
                      handler: () {
                        Navigator.of(
                          context,
                        ).pushNamed(MyOrderScreen.routeName);
                      },
                    ),
                    SizedBox(height: 10),
                    MoreCard(
                      image: Image.asset(
                        Helper.getAssetName("noti.png", "virtual"),
                      ),
                      name: "Notifications",
                      isNoti: true,
                      handler: () {
                        Navigator.of(context).pushNamed(AppRoutes.notification);
                      },
                    ),
                    SizedBox(height: 10),
                    MoreCard(
                      image: Image.asset(
                        Helper.getAssetName("mail.png", "virtual"),
                      ),
                      name: "Inbox",
                      handler: () {
                        Navigator.of(context).pushNamed(InboxScreen.routeName);
                      },
                    ),
                    SizedBox(height: 10),
                    MoreCard(
                      image: Image.asset(
                        Helper.getAssetName("info.png", "virtual"),
                      ),
                      name: "About Us",
                      handler: () {
                        Navigator.of(context).pushNamed(AboutScreen.routeName);
                      },
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
          Positioned(bottom: 0, left: 0, child: AppNavbar(more: true)),
        ],
      ),
    );
  }
}
