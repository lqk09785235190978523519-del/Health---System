import 'package:dio/dio.dart';
import '../config/api_config.dart';

class PatientService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,        // ⭐ BẮT BUỘC PHẢI CÓ
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 10),
    ),
  );

  // ==============================================
  // 1) GET PROFILES
  // ==============================================
  Future<List<Map<String, dynamic>>> fetchProfiles(int userId) async {
    try {
      final url = "${ApiConfig.profiles}/$userId";  // ⭐ ĐÚNG URL
      final res = await _dio.get(url);

      final data = res.data is Map && res.data["data"] != null
          ? res.data["data"]
          : res.data;

      return List<Map<String, dynamic>>.from(
          data.map((e) => Map<String, dynamic>.from(e))
      );
    } catch (e) {
      print("❌ fetchProfiles error: $e");
      return [];
    }
  }

  // ==============================================
  // 2) CREATE PROFILE
  // ==============================================
  Future<Map<String, dynamic>?> createProfile(Map<String, dynamic> data) async {
    try {
      print("📤 POST: ${ApiConfig.profiles}");
      print("Body: $data");

      final res = await _dio.post("/Profiles", data: data);

      print("📥 RESPONSE: ${res.data}");
      return Map<String, dynamic>.from(res.data);
    } on DioException catch (e) {
      print("❌ Dio Error: ${e.message}");
      print("❌ Response: ${e.response?.data}");
      return null;
    }
  }

  // ==============================================
  // 3) UPDATE PROFILE
  // ==============================================
  Future<Map<String, dynamic>?> updateProfile(Map<String, dynamic> data) async {
    try {
      final url = ApiConfig.profileUpdate; // ⭐ /api/Profiles/update
      final res = await _dio.put(url, data: data);
      return Map<String, dynamic>.from(res.data);
    } catch (e) {
      print("❌ updateProfile error: $e");
      return null;
    }
  }

  // ==============================================
  // 4) DELETE PROFILE
  // ==============================================
  Future<Map<String, dynamic>?> deleteProfile(String profileId) async {
    try {
      final url = "${ApiConfig.profiles}/$profileId";  // ⭐ /api/Profiles/{id}
      final res = await _dio.delete(url);

      return Map<String, dynamic>.from(res.data);
    } catch (e) {
      print("❌ deleteProfile error: $e");
      return null;
    }
  }
}

