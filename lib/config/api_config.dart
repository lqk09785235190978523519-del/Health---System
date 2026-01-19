class ApiConfig {
  // ============================
  // 🔵 SERVER CONFIG
  // ============================

  /// Nếu chạy Android Emulator → dùng 10.0.2.2
  /// Nếu chạy điện thoại thật → đổi sang IP máy backend (vd: 192.168.1.8)
  static const String host = "10.0.2.2";
  static const String port = "7143";

  /// Base URL cho API
  static const String baseUrl = "http://$host:$port/api";

  /// Base URL cho hình ảnh (backend đang trả trong folder /uploads)
  static const String imageBaseUrl = "http://$host:$port/result-images";

  // =======================================================
  // 🔹 USERS (Đăng ký / Đăng nhập)
  // =======================================================
  static const String userLogin = "$baseUrl/Users/login";
  static const String userRegister = "$baseUrl/Users/register";
  static const String uploadAvatar = "$baseUrl/Users/upload-avatar";
  static const String avatarBaseUrl = "http://$host:$port/uploads/avatars";



  // =======================================================
  // 🔹 HOSPITAL ACCOUNTS (Tài khoản nhân viên bệnh viện)
  // =======================================================
  static const String hospitalLogin = "$baseUrl/HospitalAccounts/login";


  // =======================================================
  // 🔹 APPOINTMENTS (Lịch khám)
  // =======================================================
  static const String appointments = "$baseUrl/Appointments";
  static const String appointmentById = "$baseUrl/Appointments/{id}";
  static const String setResultDate = "$baseUrl/Appointments/SetResultDate";


  // =======================================================
  // 🔹 BOOKING (Đặt lịch)
  // =======================================================
  static const String bookingCreate = "$baseUrl/Booking/create";
  static const String bookingList = "$baseUrl/Booking/list";
  static const String bookingDetail = "$baseUrl/Booking/detail";


  // =======================================================
  // 🔹 DEPARTMENTS (Khoa)
  // =======================================================
  static const String departments = "$baseUrl/Departments";


  // =======================================================
  // 🔹 DOCTORS (Bác sĩ)
  // =======================================================
  static const String doctors = "$baseUrl/Doctors";

  // =======================================================
  // 🔹 BLOOD PRESSURE (Theo dõi huyết áp tại nhà)
  // =======================================================
  static const String bloodPressureBase = "$baseUrl/bp";

  // =======================================================
  // 🔹 WEIGHT TRACKING (Theo dõi cân nặng – chiều cao – BMI)
  // =======================================================
  static const String weightBase = "$baseUrl/weight";



  // =======================================================
  // 🔹 HEALTH RECORDS (Hồ sơ sức khỏe)
  // =======================================================
  static const String healthVisits = "$baseUrl/HealthRecords/visits";
  static const String healthVisitDetail = "$baseUrl/HealthRecords/visit";


  // =======================================================
  // 🔹 MEDICAL RESULT (Kết quả khám)
  // =======================================================
  static const String uploadResult = "$baseUrl/MedicalResult/UploadResult";
  static const String medicalResult = "$baseUrl/MedicalResult";


  // =======================================================
  // 🔹 PAYMENTS (Thanh toán)
  // =======================================================
  static const String paymentCreate = "$baseUrl/Payments/create";


  // =======================================================
  // 🔹 PROFILES (Hồ sơ bệnh nhân)
  // =======================================================
  static const String profiles = "$baseUrl/Profiles";
  static const String profileByUser = "$baseUrl/Profiles";
  static const String profileUpdate = "$baseUrl/Profiles/update";
  static const String profileDelete = "$baseUrl/Profiles";


  // =======================================================
  // 🔹 SCHEDULES (Lịch khám theo khoa)
  // =======================================================
  static const String schedulesByDept = "$baseUrl/Schedules/department";


  // =======================================================
  // 🔹 NOTIFICATIONS (Thông báo)
  // =======================================================
  static const String notifications = "$baseUrl/Notifications";
}
