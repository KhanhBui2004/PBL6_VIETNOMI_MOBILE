// import 'package:flutter/material.dart';

// class PaginationWidget extends StatelessWidget {
//   final int currentPage;
//   final int totalPages;
//   final Function(int) onPageChanged;

//   const PaginationWidget({
//     Key? key,
//     required this.currentPage,
//     required this.totalPages,
//     required this.onPageChanged,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     if (totalPages <= 1) return const SizedBox.shrink();

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
//       color: Colors.grey.shade100,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // Nút Previous
//           IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: currentPage > 1
//                 ? () => onPageChanged(currentPage - 1)
//                 : null,
//           ),

//           // Số trang (giới hạn hiển thị 5 trang để gọn gàng)
//           Flexible(
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 children: List.generate(totalPages, (index) {
//                   final page = index + 1;
//                   if ((page - currentPage).abs() > 2 &&
//                       page != 1 &&
//                       page != totalPages) {
//                     return const SizedBox.shrink(); // bỏ bớt số xa
//                   }

//                   return Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: currentPage == page
//                             ? Colors.orange
//                             : Colors.grey.shade300,
//                         foregroundColor: currentPage == page
//                             ? Colors.white
//                             : Colors.black,
//                         minimumSize: const Size(40, 36),
//                         padding: EdgeInsets.zero,
//                       ),
//                       onPressed: () => onPageChanged(page),
//                       child: Text("$page"),
//                     ),
//                   );
//                 }),
//               ),
//             ),
//           ),

//           // Nút Next
//           IconButton(
//             icon: const Icon(Icons.arrow_forward),
//             onPressed: currentPage < totalPages
//                 ? () => onPageChanged(currentPage + 1)
//                 : null,
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final int maxPagesToShow;

  const PaginationWidget({
    Key? key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.maxPagesToShow = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    int startPage = (currentPage - (maxPagesToShow ~/ 2)).clamp(1, totalPages);
    int endPage = (startPage + maxPagesToShow - 1).clamp(1, totalPages);

    if (endPage - startPage + 1 < maxPagesToShow) {
      startPage = (endPage - maxPagesToShow + 1).clamp(1, totalPages);
    }

    List<Widget> buttons = [];

    // First + Prev
    if (currentPage > 1) {
      buttons.add(
        IconButton(
          icon: const Icon(Icons.first_page),
          onPressed: () => onPageChanged(1),
        ),
      );
      buttons.add(
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onPageChanged(currentPage - 1),
        ),
      );
    }

    // Numbered pages
    for (int i = startPage; i <= endPage; i++) {
      buttons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: currentPage == i
                  ? Colors.orange
                  : Colors.grey.shade300,
              foregroundColor: currentPage == i ? Colors.white : Colors.black,
              minimumSize: const Size(40, 36),
              padding: EdgeInsets.zero,
            ),
            onPressed: () => onPageChanged(i),
            child: Text("$i"),
          ),
        ),
      );
    }

    // Next + Last
    if (currentPage < totalPages) {
      buttons.add(
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onPageChanged(currentPage + 1),
        ),
      );
      buttons.add(
        IconButton(
          icon: const Icon(Icons.last_page),
          onPressed: () => onPageChanged(totalPages),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      color: Colors.grey.shade100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: buttons,
      ),
    );
  }
}
