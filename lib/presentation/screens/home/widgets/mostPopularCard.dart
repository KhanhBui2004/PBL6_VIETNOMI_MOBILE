import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class MostPopularCard extends StatelessWidget {
  const MostPopularCard({
    super.key,
    required String name,
    required Image image,
    required double rating,
    required int count,
  }) : _name = name,
       _image = image,
       _rating = rating,
       _count = count;

  final String _name;
  final Image _image;
  final double _rating;
  final int _count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // ✅ cho phép co lại
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 300,
              height: 180,
              child: _image,
            ), // giảm chiều cao ảnh
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              _name,
              style: Helper.getTheme(
                context,
              ).headlineLarge?.copyWith(color: AppColors.primary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              // const Text("Cafe"),
              const SizedBox(width: 5),
              Image.asset(
                Helper.getAssetName("star_filled.png", "virtual"),
                height: 16,
              ),
              const SizedBox(width: 5),
              Text("$_rating", style: TextStyle(color: AppColors.orange)),
              const SizedBox(width: 5),
              _count == 0
                  ? Text("(Chưa có lượt đánh giá)")
                  : Text("($_count lượt đánh giá)"),
            ],
          ),
        ],
      ),
    );
  }
}
