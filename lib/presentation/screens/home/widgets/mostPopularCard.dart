import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class MostPopularCard extends StatelessWidget {
  const MostPopularCard({Key? key, required String name, required Image image})
    : _name = name,
      _image = image,
      super(key: key);

  final String _name;
  final Image _image;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(width: 300, height: 200, child: _image),
        ),
        SizedBox(height: 10),
        Text(
          _name,
          style: Helper.getTheme(
            context,
          ).headlineLarge?.copyWith(color: AppColors.primary),
        ),
        Row(
          children: [
            Text("Cafe"),
            SizedBox(width: 5),
            Padding(
              padding: const EdgeInsets.only(bottom: 5.0),
              child: Text(
                ".",
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(width: 5),
            Text("Western Food"),
            SizedBox(width: 20),
            Image.asset(Helper.getAssetName("star_filled.png", "virtual")),
            SizedBox(width: 5),
            Text("4.9", style: TextStyle(color: AppColors.orange)),
          ],
        ),
      ],
    );
  }
}
