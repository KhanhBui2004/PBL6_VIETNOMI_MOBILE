import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';

class ForgotpwService {
  final Dio _dio = Dio();

  Future<String> forgotPW(String email) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.fgPW,
        data: {'email': email},
      );
      print("response data: ${response.data}");

      return response.data['message'];
    } on DioException catch (e) {
      throw Exception("Lỗi gửi yêu cầu quên mật khẩu: ${e.message}");
    }
  }
}

class VerifyOTPService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOTP,
        data: {'email': email, 'OTP': otp},
      );
      print("response data: ${response.data}");

      return {
        'code': response.data['code'],
        'message': response.data['message'],
      };
    } on DioException catch (e) {
      throw Exception("Lỗi gửi OTP: ${e.message}");
    }
  }
}

class ResetPw {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> resetPw(String email, String newpw) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.rsPW,
        data: {'email': email, 'newPassword': newpw},
      );
      print("response data: ${response.data}");

      return {
        'code': response.data['code'],
        'message': response.data['message'],
      };
    } on DioException catch (e) {
      throw Exception("Lỗi thiết lập mật khẩu mới: ${e.message}");
    }
  }
}
