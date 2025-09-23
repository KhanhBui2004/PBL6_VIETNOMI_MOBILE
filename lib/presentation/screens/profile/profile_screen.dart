import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/data/models/user_model.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/app_navbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userJson = await _secureStorage.read(key: "user");
    if (userJson != null) {
      final user = User.fromJson(jsonDecode(userJson));
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = _user!;

    return Scaffold(
      body: SafeArea(
        child: Container(
          height: Helper.getScreenHeight(context),
          width: Helper.getScreenWidth(context),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Profile",
                        style: Helper.getTheme(context).headlineMedium,
                      ),
                      Image.asset(Helper.getAssetName("cart.png", "virtual")),
                    ],
                  ),
                  SizedBox(height: 20),
                  ClipOval(
                    child: Stack(
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          child: Image.network(user.image, fit: BoxFit.cover),
                        ),
                        Positioned(
                          bottom: 0,
                          child: Container(
                            height: 20,
                            width: 80,
                            color: Colors.black.withOpacity(0.3),
                            child: Image.asset(
                              Helper.getAssetName("camera.png", "virtual"),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        Helper.getAssetName("edit_filled.png", "virtual"),
                      ),
                      SizedBox(width: 5),
                      Text(
                        "Edit Profile",
                        style: TextStyle(color: AppColors.orange),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Hi there ${user.firstName}!",
                    style: Helper.getTheme(
                      context,
                    ).headlineLarge?.copyWith(color: AppColors.primary),
                  ),
                  SizedBox(height: 5),
                  Text("Sign Out"),
                  SizedBox(height: 40),
                  CustomFormImput(label: "First Name", value: user.firstName),
                  SizedBox(height: 20),
                  CustomFormImput(label: "Last Name", value: user.lastName),
                  SizedBox(height: 20),
                  CustomFormImput(label: "Email", value: user.email),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Password",
                    value: "Emilia Clarke",
                    isPassword: true,
                  ),
                  SizedBox(height: 20),
                  CustomFormImput(
                    label: "Confirm Password",
                    value: "Emilia Clarke",
                    isPassword: true,
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      child: Text("Save"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppNavbar(profile: true),
    );
  }
}

class CustomFormImput extends StatelessWidget {
  const CustomFormImput({
    Key? key,
    required String label,
    required String value,
    bool isPassword = false,
  }) : _label = label,
       _value = value,
       _isPassword = isPassword,
       super(key: key);

  final String _label;
  final String _value;
  final bool _isPassword;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.only(left: 40),
      decoration: ShapeDecoration(
        shape: StadiumBorder(),
        color: AppColors.placeholderBg,
      ),
      child: TextFormField(
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: _label,
          contentPadding: const EdgeInsets.only(top: 10, bottom: 10),
        ),
        obscureText: _isPassword,
        initialValue: _value,
        style: TextStyle(fontSize: 14),
      ),
    );
  }
}
