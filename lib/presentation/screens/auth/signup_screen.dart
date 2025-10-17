import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/data/services/auth/register_service.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/customTextInput.dart';
import '../../routes/app_routes.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<SignUpScreen> {
  final RegisterService _registerService = RegisterService();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cfpasswordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;

  Future<void> _handleSignup() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final cfpassword = _cfpasswordController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();

    // ✅ Kiểm tra rỗng
    if (username.isEmpty ||
        password.isEmpty ||
        cfpassword.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Hãy điền đầy đủ các thông tin!")),
      );
      return;
    }

    // ✅ Kiểm tra username hợp lệ (bắt đầu bằng chữ, không khoảng trắng, không ký tự đặc biệt)
    final usernameRegex = RegExp(r'^[a-zA-Z][a-zA-Z0-9]*$');
    if (!usernameRegex.hasMatch(username)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Username phải bắt đầu bằng chữ, không chứa khoảng trắng hoặc ký tự đặc biệt!",
          ),
        ),
      );
      return;
    }

    // ✅ Kiểm tra password có khớp không
    if (_passwordController.text != _cfpasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mật khẩu và Xác nhận mật khẩu không khớp!"),
        ),
      );
      return; // ❌ Dừng không gọi API
    }

    // ✅ Kiểm tra email hợp lệ
    if (email.isEmpty ||
        !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Email không hợp lệ!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _registerService.signup(
        _firstNameController.text,
        _lastNameController.text,
        _usernameController.text,
        _passwordController.text,
        _emailController.text,
      );

      if (!mounted) return;

      // ✅ Thông báo đăng ký thành công
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đăng ký thành công!")));

      // ✅ Chuyển sang trang login
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Đăng ký thất bại: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: Helper.getScreenWidth(context),
        height: Helper.getScreenHeight(context),
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
            child: Column(
              children: [
                Text("Đăng ký", style: Helper.getTheme(context).headlineSmall),
                Spacer(),
                Text("Hãy điền đầy đủ các thông tin bên dưới"),
                Spacer(),
                CustomTextInput(
                  hintText: "Tên",
                  controller: _firstNameController,
                ),
                Spacer(),
                CustomTextInput(
                  hintText: "Họ",
                  controller: _lastNameController,
                ),
                Spacer(),
                CustomTextInput(
                  hintText: "Tên đăng nhập",
                  controller: _usernameController,
                ),
                Spacer(),
                CustomTextInput(
                  hintText: "Mật khẩu",
                  controller: _passwordController,
                ),
                Spacer(),
                CustomTextInput(
                  hintText: "Nhập lại mật khẩu",
                  controller: _cfpasswordController,
                ),
                Spacer(),
                CustomTextInput(
                  hintText: "Email",
                  controller: _emailController,
                ),
                Spacer(),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _handleSignup();
                    },
                    child: Text("Đăng ký"),
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Bạn đã có tài khoản?"),
                      Text(
                        "Đăng nhập",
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
