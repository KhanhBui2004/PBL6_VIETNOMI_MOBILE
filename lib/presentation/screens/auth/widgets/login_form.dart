import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_textfield.dart';
import '../../../controllers/auth_controller.dart';
import '../../../routes/app_routes.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _handleLogin() async {
    final authController = context.read<AuthController>();

    try {
      await authController.login(
        _usernameController.text,
        _passwordController.text,
      );
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    return Column(
      children: [
        AppTextField(label: "Tên đăng nhập", controller: _usernameController),
        const SizedBox(height: 16),
        AppTextField(
          label: "Mật khẩu",
          controller: _passwordController,
          obscureText: true,
        ),
        const SizedBox(height: 24),
        AppButton(
          label: "Đăng nhập",
          onPressed: _handleLogin,
          isLoading: authController.isLoading,
        ),
      ],
    );
  }
}
