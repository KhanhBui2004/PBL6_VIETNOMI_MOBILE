import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

// class MostPopularCard extends StatelessWidget {
//   const MostPopularCard({Key? key, required String name, required Image image})
//     : _name = name,
//       _image = image,
//       super(key: key);

//   final String _name;
//   final Image _image;

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: Container(width: 300, height: 200, child: _image),
//         ),
//         SizedBox(height: 10),
//         Text(
//           _name,
//           style: Helper.getTheme(
//             context,
//           ).headlineLarge?.copyWith(color: AppColors.primary),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         const SizedBox(height: 4),
//         Row(
//           children: [
//             Text("Cafe"),
//             SizedBox(width: 5),
//             Padding(
//               padding: const EdgeInsets.only(bottom: 5.0),
//               child: Text(
//                 ".",
//                 style: TextStyle(
//                   color: AppColors.orange,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//             ),
//             SizedBox(width: 5),
//             Text("Western Food"),
//             SizedBox(width: 20),
//             Image.asset(
//               Helper.getAssetName("star_filled.png", "virtual"),
//               height: 16,
//             ),

//             SizedBox(width: 5),
//             Text("4.9", style: TextStyle(color: AppColors.orange)),
//           ],
//         ),
//       ],
//     );
//   }
// }

class MostPopularCard extends StatelessWidget {
  const MostPopularCard({Key? key, required String name, required Image image})
    : _name = name,
      _image = image,
      super(key: key);

  final String _name;
  final Image _image;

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
              const Text("Cafe"),
              const SizedBox(width: 5),
              const Padding(
                padding: EdgeInsets.only(bottom: 5.0),
                child: Text(
                  ".",
                  style: TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Text("Western Food"),
              const SizedBox(width: 20),
              Image.asset(
                Helper.getAssetName("star_filled.png", "virtual"),
                height: 16,
              ),
              const SizedBox(width: 5),
              const Text("4.9", style: TextStyle(color: AppColors.orange)),
            ],
          ),
        ],
      ),
    );
  }
}
