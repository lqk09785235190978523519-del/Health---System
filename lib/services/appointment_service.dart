import 'package:dio/dio.dart';
import 'api_service.dart';

class AppointmentService {
  final ApiService _api = ApiService();

  Future<bool> createAppointment({
    required int userId,
    required int scheduleId,
    required String appointmentDate,
    String? note,
  }) async {
    final res = await _api.post(
      '/Appointments',
      {
        "UserID": userId,
        "ScheduleID": scheduleId,
        "AppointmentDate": appointmentDate,
        "Status": "pending",
        "Note": note ?? "",
      },
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
