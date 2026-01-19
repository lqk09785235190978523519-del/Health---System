import 'package:dio/dio.dart';
import '../config/api_config.dart';

class PaymentService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // =======================================
  // 1) TẠO PAYMENT (lưu vào bảng payments)
  // =======================================
  Future<Map<String, dynamic>> createPayment(Map<String, dynamic> data) async {
    final url = "${ApiConfig.baseUrl}/payments/create";

    final Response res = await _dio.post(url, data: data);

    return Map<String, dynamic>.from(res.data);
  }

  // ===============================
  // 2) LẤY PAYMENT THEO USER
  // ===============================
  Future<List<dynamic>> getPaymentsByUser(int userId) async {
    final url = "${ApiConfig.baseUrl}/payments/user/$userId";
    final res = await _dio.get(url);
    return List<dynamic>.from(res.data);
  }

  // ===============================
  // 3) LẤY PAYMENT THEO TRANSACTION ID
  // ===============================
  Future<Map<String, dynamic>> getPaymentByTransaction(String transId) async {
    final url = "${ApiConfig.baseUrl}/payments/transaction/$transId";
    final res = await _dio.get(url);
    return Map<String, dynamic>.from(res.data);
  }
}
