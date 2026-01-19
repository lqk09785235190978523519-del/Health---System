import 'package:dio/dio.dart';
import '../config/api_config.dart';

class ScheduleService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ));

  Future<Map<String, dynamic>> fetchByDepartmentAndDate(
      int departmentId, String date) async {

    final url = "${ApiConfig.baseUrl}/Schedules/department/$departmentId/date/$date";

    final res = await _dio.get(url);

    return Map<String, dynamic>.from(res.data);
  }

  // 🔹 Lấy lịch theo doctor + date
  Future<List<dynamic>> fetchDoctorByDate(int doctorId, String date) async {
    final url = "${ApiConfig.baseUrl}/Schedules/doctor/$doctorId/date/$date";

    final res = await _dio.get(url);
    return List<dynamic>.from(res.data);
  }
}
