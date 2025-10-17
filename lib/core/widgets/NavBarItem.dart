import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class NavBarItem extends StatelessWidget {
  final bool isActive;
  // final String label;
  final String icon;
  final String activeIcon;
  final String routeName;

  const NavBarItem({
    super.key,
    required this.isActive,
    // required this.label,
    required this.icon,
    required this.activeIcon,
    required this.routeName,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          Navigator.of(context).pushReplacementNamed(routeName);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            isActive
                ? Helper.getAssetName(activeIcon, "virtual")
                : Helper.getAssetName(icon, "virtual"),
            // width: 25,
            // height: 25,
          ),
          // Text(
          //   label,
          //   style: TextStyle(color: isActive ? AppColors.orange : Colors.black),
          // ),
        ],
      ),
    );
  }
}
