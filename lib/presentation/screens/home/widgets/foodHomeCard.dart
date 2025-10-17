import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class Foodhomecard extends StatelessWidget {
  const Foodhomecard({
    Key? key,
    required String name,
    required Image image,
    required double rating,
  }) : _image = image,
       _name = name,
       _rating = rating,
       super(key: key);

  final String _name;
  final Image _image;
  final double _rating;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image responsive
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: double.infinity,
              height: screenWidth * 0.6,
              child: _image,
            ), // giảm chiều cao ảnh
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(_name, style: Helper.getTheme(context).displaySmall),
          ),
          const SizedBox(height: 5),
          // Row dài đổi thành Wrap
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              runSpacing: 5,
              children: [
                Image.asset(
                  Helper.getAssetName("star_filled.png", "virtual"),
                  width: 16,
                  height: 16,
                ),
                Text('$_rating', style: TextStyle(color: AppColors.orange)),
                // Text("(124 ratings)"),
                // Text("Cafe"),
                // Text(
                //   ".",
                //   style: TextStyle(
                //     color: AppColors.orange,
                //     fontWeight: FontWeight.w900,
                //   ),
                // ),
                // Text("Western Food"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
