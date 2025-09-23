// // ignore_for_file: file_names

// import 'package:flutter/material.dart';
// import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
// import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

// class SearchBar extends StatelessWidget {
//   final String title;

//   SearchBar({required this.title});
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Container(
//         height: 50,
//         width: double.infinity,
//         decoration: ShapeDecoration(
//           shape: StadiumBorder(),
//           color: AppColors.placeholderBg,
//         ),
//         child: TextField(
//           decoration: InputDecoration(
//             border: InputBorder.none,
//             prefixIcon: Image.asset(
//               Helper.getAssetName("search_filled.png", "virtual"),
//             ),
//             hintText: title,
//             hintStyle: TextStyle(color: AppColors.placeholder, fontSize: 18),
//             contentPadding: const EdgeInsets.only(top: 17),
//           ),
//         ),
//       ),
//     );
//   }
// }

// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

class SearchBar extends StatelessWidget {
  final String title;
  final ValueChanged<String>? onChanged; // ✅ thêm callback
  final ValueChanged<String>? onSubmitted; // ✅ thêm callback
  final TextEditingController? controller; // ✅ cho phép truyền controller

  const SearchBar({
    Key? key,
    required this.title,
    this.onChanged,
    this.onSubmitted,
    this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: AppColors.placeholderBg,
        ),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            border: InputBorder.none,
            prefixIcon: Image.asset(
              Helper.getAssetName("search_filled.png", "virtual"),
            ),
            hintText: title,
            hintStyle: TextStyle(color: AppColors.placeholder, fontSize: 18),
            contentPadding: const EdgeInsets.only(top: 17),
            suffixIcon: controller != null
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      controller!.clear();
                      if (onChanged != null) onChanged!('');
                    },
                  )
                : null,
          ),
          onChanged: onChanged,
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }
}
