import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/spash/spashScreen.dart';
import 'package:provider/provider.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/routes/app_router.dart';
import 'core/constants/app_strings.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/camera_inference_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthController())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppStrings.appName,
        home: const SplashScreen(),
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
