import 'package:dio/dio.dart';
import '../config/api_config.dart';

class BookingService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 10),
      baseUrl: ApiConfig.baseUrl, // ⭐ ADD baseUrl để tránh lỗi thiếu URL
    ),
  );

  final String base = "/booking";

  // =======================
  // CREATE BOOKING
  // =======================
  Future<Map<String, dynamic>> createBooking({
    required int userId,
    required String profileId,
    required int scheduleId,
    required int timeSlotId,
    required String bookingDate,
    required String transactionId,
    String? note,
  }) async {
    final res = await _dio.post(
      "$base/create",
      data: {
        "UserID": userId,
        "ProfileID": profileId,
        "ScheduleID": scheduleId,
        "TimeSlotID": timeSlotId,
        "BookingDate": bookingDate,
        "TransactionID": transactionId,
        "Note": note ?? "",
      },
    );

    return Map<String, dynamic>.from(res.data);
  }

  // =======================
  // FILTER BOOKINGS
  // =======================
  Future<List<dynamic>> filterBookings({
    required int userId,
    required String status,
    String profileId = "all",
    String? from,
    String? to,
    String sort = "newest",
  }) async {
    final params = {
      "userId": userId,
      "status": status,
      "profileId": profileId,
      "sort": sort,
    };

    if (from != null) params["from"] = from;
    if (to != null) params["to"] = to;

    final res = await _dio.get("$base/filter", queryParameters: params);

    final raw = res.data;

    print("🔍 RAW FILTER RESPONSE: $raw");

    List list;

    if (raw is Map && raw.containsKey("data")) {
      list = List<dynamic>.from(raw["data"]);
    } else if (raw is List) {
      list = raw;
    } else {
      return [];
    }

    // ⭐ FIX: CHUYỂN {} THÀNH GIÁ TRỊ MẶC ĐỊNH AN TOÀN
    for (var item in list) {
      if (item is Map<String, dynamic>) {
        item["specialtyName"] = _fix(item["specialtyName"]);
        item["doctorName"] = _fix(item["doctorName"]);
        item["room"] = _fix(item["room"]);
        item["price"] = _fix(item["price"], number: true);
        item["startTime"] = _fix(item["startTime"]);
        item["endTime"] = _fix(item["endTime"]);
      }
    }

    return list;
  }

  // =======================
  // HELPER FIX MAP → EMPTY STRING / ZERO
  // =======================
  dynamic _fix(dynamic value, {bool number = false}) {
    if (value is Map) return number ? 0 : "";
    if (value == null) return number ? 0 : "";
    return value;
  }

  // =======================
  // OTHER APIs
  // =======================
  Future<List<dynamic>> getBookingList(int userId) async {
    final res = await _dio.get("$base/list/$userId");
    return List<dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getBookingDetail(int bookingId) async {
    final res = await _dio.get("$base/detail/$bookingId");
    return Map<String, dynamic>.from(res.data);
  }

  Future<List<dynamic>> getProfiles(int userId) async {
    final res = await _dio.get("$base/profiles/$userId");
    return List<dynamic>.from(res.data);
  }

  Future<List<dynamic>> getBookingsByStatus({
    required int userId,
    required String status,
  }) async {
    final res = await _dio.get(
      "$base/list-by-status",
      queryParameters: {"userId": userId, "status": status},
    );
    return List<dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> cancelBooking(int bookingId) async {
    try {
      final res = await _dio.post("$base/cancel/$bookingId");

      // API trả về JSON => luôn convert sang map
      return Map<String, dynamic>.from(res.data);

    } on DioException catch (e) {
      print("❌ CANCEL ERROR: ${e.response?.data}");

      // Nếu backend trả BadRequest ⇒ lấy message trả về
      if (e.response != null && e.response?.data is Map) {
        return {
          "success": false,
          "message": e.response?.data["message"] ?? "Không thể hủy lịch."
        };
      }

      // Lỗi khác (mất mạng ...)
      return {
        "success": false,
        "message": "Lỗi kết nối hoặc máy chủ không phản hồi."
      };
    } catch (e) {
      return {
        "success": false,
        "message": "Lỗi không xác định khi hủy lịch."
      };
    }
  }
}
