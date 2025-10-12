import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/NavBarItem.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:image_picker/image_picker.dart';

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  final bool home;
  final bool menu;
  final bool offer;
  final bool profile;
  final bool more;

  const AppNavbar({
    Key? key,
    this.home = false,
    this.menu = false,
    this.offer = false,
    this.profile = false,
    this.more = false,
  }) : super(key: key);

  //   final ImagePicker _picker = ImagePicker();

  // Future<void> _pickImageFromGallery() async {
  //   final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
  //   if (image != null) {
  //     // xử lý ảnh ở đây
  //   }
  // }

  // Future<void> _pickImageFromCamera() async {
  //   final XFile? image = await _picker.pickImage(source: ImageSource.camera);
  //   if (image != null) {
  //     // xử lý ảnh ở đây
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: Helper.getScreenWidth(context),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Stack(
              children: [
                // bóng
                Container(
                  height: 90,
                  width: Helper.getScreenWidth(context),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                ),
                // navbar thực
                ClipPath(
                  clipper: CustomNavBarClipper(),
                  child: Container(
                    height: 80,
                    width: Helper.getScreenWidth(context),
                    color: AppColors.placeholderBg,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        NavBarItem(
                          isActive: home,
                          label: 'Home',
                          icon: "home.png",
                          activeIcon: "home_filled.png",
                          routeName: AppRoutes.home,
                        ),
                        NavBarItem(
                          isActive: offer,
                          label: 'Favorite',
                          icon: "fav.png",
                          activeIcon: "fav_filled.png",
                          routeName: AppRoutes.offer,
                        ),
                        const SizedBox(width: 40),
                        NavBarItem(
                          isActive: profile,
                          label: 'Profile',
                          icon: "user.png",
                          activeIcon: "user_filled.png",
                          routeName: AppRoutes.profile,
                        ),
                        NavBarItem(
                          isActive: more,
                          label: 'More',
                          icon: "menu.png",
                          activeIcon: "menu_filled.png",
                          routeName: AppRoutes.more,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 70,
                height: 70,
                child: FloatingActionButton(
                  elevation: 4,
                  backgroundColor: home
                      ? AppColors.placeholder
                      : AppColors.orange,
                  shape: const CircleBorder(),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (BuildContext context) {
                        return SafeArea(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.photo_library,
                                    color: Colors.orange,
                                  ),
                                  title: const Text('Tải ảnh lên'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.img_inference_screen,
                                    );
                                  },
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.orange,
                                  ),
                                  title: const Text('Mở camera'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.camera_inference_screen,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Image.asset(
                    Helper.getAssetName("camera.png", "virtual"),
                    width: 40,
                    height: 40,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(120);
}

class CustomNavBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width * 0.3, 0);
    path.quadraticBezierTo(
      size.width * 0.375,
      0,
      size.width * 0.375,
      size.height * 0.1,
    );
    path.cubicTo(
      size.width * 0.4,
      size.height * 0.9,
      size.width * 0.6,
      size.height * 0.9,
      size.width * 0.625,
      size.height * 0.1,
    );
    path.quadraticBezierTo(size.width * 0.625, 0, size.width * 0.7, 0.1);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.lineTo(0, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}
