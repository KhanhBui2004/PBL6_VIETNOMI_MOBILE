class ApiEndpoints {
  static const baseUrl = "http://localhost:5000";
  static const login = "$baseUrl/auth/login";
  static const register = "$baseUrl/auth/register";
  static const ingredient = "$baseUrl/tag";
  static const food = "$baseUrl/food";
  static const fgPW = "$baseUrl/auth/forgot-password";
  static const rsPW = "$baseUrl/auth/reset-password";
  static const refresh = "$baseUrl/refresh";
  static const verifyOTP = "$baseUrl/verify-otp";
}
