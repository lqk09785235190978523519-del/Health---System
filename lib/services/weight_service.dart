import 'package:dio/dio.dart';
import '../config/api_config.dart';

class WeightService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {"Content-Type": "application/json"},
  ));

  final String base = ApiConfig.weightBase;

  // Chuẩn hóa ngày giờ (bỏ .000Z để MySQL không lỗi)
  String normalizeDate(String iso) {
    return iso.split(".").first; // 2025-01-04T22:00:00
  }

  // ---------------------------------------------
  Future<List<dynamic>> getList(String profileId) async {
    final res = await _dio.get("$base/list/$profileId");
    return List<dynamic>.from(res.data);
  }

  // ---------------------------------------------
  Future<Map<String, dynamic>> getStats(String profileId) async {
    final res = await _dio.get("$base/stats/$profileId");
    return Map<String, dynamic>.from(res.data);
  }

  // ---------------------------------------------
  Future<bool> addRecord({
    required String profileId,
    required double weight,
    required double height,
    required double bmi,
    required String category,
    String? note,
    required String measuredAt,
  }) async {
    final body = {
      "profileId": profileId,
      "weight": weight,
      "height": height,
      "bmi": bmi,
      "category": category,
      "note": note ?? "",
      "measuredAt": normalizeDate(measuredAt),
    };

    print("📤 ADD BODY = $body");

    final res = await _dio.post("$base/add", data: body);

    print("📥 ADD RESPONSE = ${res.data}");

    return res.data["success"].toString().toLowerCase() == "true";
  }

  // ---------------------------------------------
  Future<bool> updateRecord({
    required int id,
    required String profileId,
    required double weight,
    required double height,
    required double bmi,
    required String category,
    required String measuredAt,
    String? note,
  }) async {
    final body = {
      "profileId": profileId,
      "weight": weight,
      "height": height,
      "bmi": bmi,
      "category": category,
      "note": note ?? "",
      "measuredAt": normalizeDate(measuredAt),
    };

    print("📤 UPDATE BODY = $body");

    try {
      final res = await _dio.put("$base/update/$id", data: body);

      print("📥 UPDATE RESPONSE = ${res.data}");

      return res.data["success"].toString().toLowerCase() == "true";
    } catch (e) {
      print("❌ UPDATE ERROR = $e");
      return false;
    }
  }

  // ---------------------------------------------
  Future<bool> deleteRecord(int id) async {
    final res = await _dio.delete("$base/delete/$id");
    return res.data["success"].toString().toLowerCase() == "true";
  }
}
