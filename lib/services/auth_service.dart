import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../utils/data_utils.dart';

class AuthService {
  final Dio _dio = Dio();

  // ==============================================
  // 🔵 LOGIN
  // ==============================================
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/Users/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"Email": email, "Password": password}),
      );

      return res.statusCode == 200 ? jsonDecode(res.body) : null;
    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 REGISTER
  // ==============================================
  Future<Map<String, dynamic>?> registerUser({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? gender,
    String? birthDate,
  }) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/Users/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "FullName": fullName,
          "Email": email,
          "Password": password,
          "Phone": phone ?? "",
          "Gender": gender ?? "Không xác định",
          "BirthDate": birthDate,
        }),
      );

      return res.statusCode == 200 ? jsonDecode(res.body) : null;
    } catch (e) {
      print("Register error: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 UPDATE USER (không upload ảnh)
  // ==============================================
  Future<Map<String, dynamic>?> updateUser({
    required int userId,
    required String fullName,
    required String email,
    required String phone,
    required String gender,
    String? birthDate,
    String? avatar,
  }) async {
    try {
      final res = await http.put(
        Uri.parse("${ApiConfig.baseUrl}/Users/update/$userId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "FullName": fullName,
          "Email": email,
          "Phone": phone,
          "Gender": gender,
          "BirthDate": birthDate,
          "Avatar": avatar, // backend nhận string
        }),
      );

      return res.statusCode == 200 ? jsonDecode(res.body) : null;
    } catch (e) {
      print("Update error: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 VERIFY CURRENT PASSWORD
  // ==============================================
  Future<Map<String, dynamic>?> verifyCurrentPassword({
    required int userId,
    required String currentPassword,
  }) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/Users/verify-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"UserId": userId, "CurrentPassword": currentPassword}),
      );

      return jsonDecode(res.body);
    } catch (e) {
      print("Error verifyCurrentPassword: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 SEND OTP
  // ==============================================
  Future<Map<String, dynamic>?> sendOtp(int userId) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/Users/send-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"UserId": userId}),
      );

      return jsonDecode(res.body);
    } catch (e) {
      print("Error sendOtp: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 VERIFY OTP
  // ==============================================
  Future<Map<String, dynamic>?> verifyOtp(int userId, String otp) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/Users/verify-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"UserId": userId, "OTP": otp}),
      );

      return jsonDecode(res.body);
    } catch (e) {
      print("Error verifyOtp: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 CHANGE PASSWORD
  // ==============================================
  Future<Map<String, dynamic>?> changePassword({
    required int userId,
    required String newPassword,
  }) async {
    try {
      final res = await http.put(
        Uri.parse("${ApiConfig.baseUrl}/Users/change-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"UserId": userId, "NewPassword": newPassword}),
      );

      return jsonDecode(res.body);
    } catch (e) {
      print("Error changePassword: $e");
      return null;
    }
  }

  // ==============================================
  // 🔵 UPLOAD AVATAR (multipart/form-data)
  // ==============================================
  Future<String?> uploadAvatar(int userId, File file) async {
    try {
      final url = "${ApiConfig.baseUrl}/Users/upload-avatar/$userId";

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          file.path,
          filename: file.path.split("/").last,
        ),
      });

      final response = await _dio.post(
        url,
        data: formData,
        options: Options(contentType: "multipart/form-data"),
      );

      if (response.statusCode == 200 && response.data["success"] == true) {
        print("🎉 Upload avatar thành công → ${response.data['avatar']}");
        return response.data["avatar"];
      }

      print("❌ Upload avatar failed → ${response.data}");
      return null;
    } catch (e) {
      print("🔥 Upload avatar error: $e");
      return null;
    }
  }
}
