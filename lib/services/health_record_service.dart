import 'package:dio/dio.dart';
import 'api_service.dart';

class HealthRecordService {
  final ApiService _api = ApiService();

  /// =======================================================
  /// 1️⃣ Lấy danh sách lần khám
  /// =======================================================
  Future<List<Map<String, dynamic>>> fetchVisits(String profileId) async {
    try {
      final Response res =
      await _api.get("/healthrecords/visits/$profileId");

      if (res.data is List) {
        return List<Map<String, dynamic>>.from(res.data);
      }

      return [];
    } on DioException catch (e) {
      print("❌ fetchVisits Dio error: ${e.message}");
      print("❌ response: ${e.response?.data}");
      return [];
    } catch (e) {
      print("❌ fetchVisits error: $e");
      return [];
    }
  }

  /// =======================================================
  /// 2️⃣ Lấy chi tiết 1 lần khám
  /// =======================================================
  Future<Map<String, dynamic>?> fetchVisitDetail(int appointmentId) async {
    try {
      final Response res =
      await _api.get("/healthrecords/visit/$appointmentId");

      if (res.data == null) return null;

      return Map<String, dynamic>.from(res.data);
    } on DioException catch (e) {
      print("❌ fetchVisitDetail Dio error: ${e.message}");
      print("❌ response: ${e.response?.data}");
      return null;
    } catch (e) {
      print("❌ fetchVisitDetail error: $e");
      return null;
    }
  }
}
