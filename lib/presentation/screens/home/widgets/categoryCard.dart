import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({Key? key, required Image image, required String name})
    : _image = image,
      _name = name,
      super(key: key);

  final String _name;
  final Image _image;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(width: 100, height: 100, child: _image),
        ),
        SizedBox(height: 5),
        Text(
          _name,
          style: Helper.getTheme(
            context,
          ).headlineLarge?.copyWith(color: AppColors.primary, fontSize: 16),
        ),
      ],
    );
  }
}
