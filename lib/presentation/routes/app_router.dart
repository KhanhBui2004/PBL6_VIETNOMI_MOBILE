import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/auth/forgetPw_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/auth/newPw_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/auth/sentOTP_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/auth/signup_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/chatbot/chatBot_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/createFood_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/foodDetail_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/foodsOfTag.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/viewAllFood_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/camera_inference_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/img_inference_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/intro/intro_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/menu/dessert_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/menu/menu_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/more/more_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/more/notification/notification_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/favorite/favorite_screen.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/spash/spashScreen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/more/payment/payment_screen.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.payment:
        return MaterialPageRoute(builder: (_) => const PaymentScreen());
      case AppRoutes.offer:
        return MaterialPageRoute(builder: (_) => const FavoriteScreen());
      case AppRoutes.notification:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case AppRoutes.more:
        return MaterialPageRoute(builder: (_) => const MoreScreen());
      case AppRoutes.intro:
        return MaterialPageRoute(builder: (_) => const IntroScreen());
      case AppRoutes.newPw:
        return MaterialPageRoute(builder: (_) => const NewPwScreen());
      case AppRoutes.forgetPw:
        return MaterialPageRoute(builder: (_) => const ForgetPwScreen());
      case AppRoutes.sendOTP:
        return MaterialPageRoute(builder: (_) => const SendOTPScreen());
      case AppRoutes.dessert:
        return MaterialPageRoute(builder: (_) => const DessertScreen());
      case AppRoutes.menu:
        return MaterialPageRoute(builder: (_) => const MenuScreen());
      case AppRoutes.allfood:
        return MaterialPageRoute(builder: (_) => const ViewAllFoodScreen());
      case AppRoutes.foodsoftag:
        final id = settings.arguments as int;
        return MaterialPageRoute(builder: (_) => FoodsOfTagScreen(tagId: id));
      case AppRoutes.patchfood:
        return MaterialPageRoute(builder: (_) => const CreatefoodScreen());
      case AppRoutes.chatbot:
        return MaterialPageRoute(builder: (_) => const ChatbotScreen());
      case AppRoutes.detail:
        final id = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => FoodDetailScreen(foodId: id));
      case AppRoutes.camera_inference_screen:
        return MaterialPageRoute(builder: (_) => const CameraInferenceScreen());
      case AppRoutes.img_inference_screen:
        return MaterialPageRoute(builder: (_) => const ImgInferenceScreen());
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Trang không tồn tại'))),
        );
    }
  }
}
