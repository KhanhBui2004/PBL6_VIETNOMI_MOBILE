import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class RecentItemCard extends StatelessWidget {
  const RecentItemCard({Key? key, required String name, required Image image})
    : _name = name,
      _image = image,
      super(key: key);

  final String _name;
  final Image _image;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(width: 80, height: 80, child: _image),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Container(
            // height: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _name,
                  style: Helper.getTheme(
                    context,
                  ).headlineLarge?.copyWith(color: AppColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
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
                  ],
                ),
                Row(
                  children: [
                    Image.asset(
                      Helper.getAssetName("star_filled.png", "virtual"),
                      height: 16,
                    ),
                    SizedBox(width: 5),
                    Text("4.9", style: TextStyle(color: AppColors.orange)),
                    SizedBox(width: 10),
                    Text('(124) Ratings'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
