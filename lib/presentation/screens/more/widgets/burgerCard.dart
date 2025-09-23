import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';

class BurgerCard extends StatelessWidget {
  const BurgerCard({
    required String name,
    required String price,
    bool isLast = false,
  }) : _name = name,
       _price = price,
       _isLast = isLast;

  final String _name;
  final String _price;
  final bool _isLast;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border(
          bottom: _isLast
              ? BorderSide.none
              : BorderSide(color: AppColors.placeholder.withOpacity(0.25)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "${_name} x1",
              style: TextStyle(color: AppColors.primary, fontSize: 16),
            ),
          ),
          Text(
            "\$$_price",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
