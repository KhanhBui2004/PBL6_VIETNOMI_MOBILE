import 'package:flutter/material.dart';

import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/customTextInput.dart';
import 'package:pbl6_vietnomi_mobile/data/services/auth/auth_service.dart';
import '../../routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);

    try {
      final user = await _authService.login(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );

      // Nếu login thành công → chuyển sang HomeScreen
      if (user.id.isNotEmpty && user.username.isNotEmpty) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }

        print("User login thành công: ${user.username}");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sai tài khoản hoặc mật khẩu")),
        );
      }
    } catch (e) {
      // Nếu login thất bại → hiển thị thông báo
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Đăng nhập thất bại: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: Helper.getScreenHeight(context),
        width: Helper.getScreenWidth(context),
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
            child: Column(
              children: [
                Text("Login", style: Helper.getTheme(context).headlineSmall),
                const Spacer(),
                CustomTextInput(
                  controller: _usernameController,
                  hintText: "Username",
                ),
                const Spacer(),
                CustomTextInput(
                  controller: _passwordController,
                  hintText: "Password",
                  obscureText: true,
                ),
                const Spacer(),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Login"),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.forgetPw);
                  },
                  child: Text("Forget your password?"),
                ),
                Spacer(flex: 2),
                // Text("or Login With"),
                // Spacer(),
                // SizedBox(
                //   height: 50,
                //   width: double.infinity,
                //   child: ElevatedButton(
                //     style: ButtonStyle(
                //       backgroundColor: MaterialStateProperty.all(
                //         Color(0xFF367FC0),
                //       ),
                //     ),
                //     onPressed: () {},
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Image.asset(Helper.getAssetName("fb.png", "virtual")),
                //         SizedBox(width: 30),
                //         Text(
                //           "Login with Facebook",
                //           style: TextStyle(color: AppColors.background),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                // Spacer(),
                // SizedBox(
                //   height: 50,
                //   width: double.infinity,
                //   child: ElevatedButton(
                //     style: ButtonStyle(
                //       backgroundColor: MaterialStateProperty.all(
                //         Color(0xFFDD4B39),
                //       ),
                //     ),
                //     onPressed: () {},
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Image.asset(
                //           Helper.getAssetName("google.png", "virtual"),
                //         ),
                //         SizedBox(width: 30),
                //         Text(
                //           "Login with Google",
                //           style: TextStyle(color: AppColors.background),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                // Spacer(flex: 4),
                GestureDetector(
                  onTap: () {
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.signup);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an Account?"),
                      Text(
                        "Sign Up",
                        style: TextStyle(
                          color: AppColors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
