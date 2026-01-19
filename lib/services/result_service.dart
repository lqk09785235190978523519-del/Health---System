import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ResultService {
  Future<bool> uploadResult({
    required int appointmentId,
    required String diagnosis,
    required String prescription,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.uploadResult),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "appointmentId": appointmentId,
        "diagnosis": diagnosis,
        "prescription": prescription,
      }),
    );

    return res.statusCode == 200;
  }
}
