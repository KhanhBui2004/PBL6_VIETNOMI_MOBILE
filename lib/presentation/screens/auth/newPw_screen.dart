import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';
import 'package:pbl6_vietnomi_mobile/core/widgets/customTextInput.dart';

class NewPwScreen extends StatelessWidget {
  const NewPwScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: Helper.getScreenWidth(context),
        height: Helper.getScreenHeight(context),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                SizedBox(height: 20),
                Text(
                  "Mật khẩu mới",
                  style: Helper.getTheme(context).headlineSmall,
                ),
                SizedBox(height: 20),
                Text(
                  "Vui lòng nhập email tài khoản của bạn để xác nhận",
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30),
                CustomTextInput(hintText: "Mật khẩu mới"),
                SizedBox(height: 20),
                CustomTextInput(hintText: "Nhập lại mật khẩu"),
                SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.intro);
                    },
                    child: Text("Tiếp"),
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
