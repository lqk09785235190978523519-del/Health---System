import 'package:dio/dio.dart';
import '../config/api_config.dart';

class BloodPressureService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  final String base = ApiConfig.bloodPressureBase;

  // =======================================================
  // 🔹 1) Lấy danh sách số đo theo Profile
  // GET /api/bp/list/{profileId}
  // =======================================================
  Future<List<dynamic>> getList(String profileId) async {
    final res = await _dio.get("$base/list/$profileId");
    return List<dynamic>.from(res.data);
  }

  // =======================================================
  // 🔹 2) Lấy thống kê min-max
  // GET /api/bp/stats/{profileId}
  // =======================================================
  Future<Map<String, dynamic>> getStats(String profileId) async {
    final res = await _dio.get("$base/stats/$profileId");
    return Map<String, dynamic>.from(res.data);
  }

  // =======================================================
  // 🔹 3) Thêm lần đo mới
  // POST /api/bp/add
  // Body: { profileId, systolic, diastolic, pulse, measuredAt, note }
  // =======================================================
  Future<bool> addRecord({
    required String profileId,
    required int systolic,
    required int diastolic,
    required int pulse,
    required String measuredAt, // "2025-11-28T00:05:00"
    String? note,
  }) async {
    final res = await _dio.post(
      "$base/add",
      data: {
        "profileId": profileId,
        "systolic": systolic,
        "diastolic": diastolic,
        "pulse": pulse,
        "measuredAt": measuredAt,
        "note": note ?? "",
      },
    );

    return res.data["success"] == true;
  }

  // =======================================================
  // 🔹 4) Update lần đo
  // PUT /api/bp/update/{id}
  // =======================================================
  Future<bool> updateRecord({
    required int id,
    required int systolic,
    required int diastolic,
    required int pulse,
    required String measuredAt,
    String? note,
  }) async {
    final res = await _dio.put(
      "$base/update/$id",
      data: {
        "systolic": systolic,
        "diastolic": diastolic,
        "pulse": pulse,
        "measuredAt": measuredAt,
        "note": note ?? "",
      },
    );

    return res.data["success"] == true;
  }

  // =======================================================
  // 🔹 5) Delete lần đo
  // DELETE /api/bp/delete/{id}
  // =======================================================
  Future<bool> deleteRecord(int id) async {
    final res = await _dio.delete("$base/delete/$id");
    return res.data["success"] == true;
  }
}
