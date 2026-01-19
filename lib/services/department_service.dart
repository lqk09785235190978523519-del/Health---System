import 'package:dio/dio.dart';
import '../config/api_config.dart';

class DepartmentService {
  final Dio _dio = Dio();

  Future<List<dynamic>> fetchDepartments() async {
    final res = await _dio.get("${ApiConfig.baseUrl}/Departments");
    return res.data;
  }
}
