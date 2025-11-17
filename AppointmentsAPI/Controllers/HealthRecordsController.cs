using AppointmentsAPI.Data;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class HealthRecordsController : ControllerBase
    {
        private readonly Database _db;

        public HealthRecordsController(Database db)
        {
            _db = db;
        }

        // =======================================================
        // BASE URL CHO ANDROID (10.0.2.2) + PORT SWAGGER
        // =======================================================
        private string GetBaseUrl()
        {
            return "http://10.0.2.2:7143";   // cố định cho máy ảo Android
        }

        // =======================================================
        // 1️⃣ GET DANH SÁCH LẦN KHÁM
        // =======================================================
        [HttpGet("visits/{profileId}")]
        public IActionResult GetVisits(string profileId)
        {
            var result = new List<object>();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
                    SELECT 
                        a.AppointmentID,
                        a.AppointmentDate,
                        a.SpecialtyName,
                        a.DoctorName,
                        a.Room,
                        r.Diagnosis,
                        r.Prescription,
                        r.ResultText,
                        r.ResultImage
                    FROM appointments a
                    LEFT JOIN results r ON r.AppointmentID = a.AppointmentID
                    WHERE a.ProfileID = @ProfileID
                    ORDER BY a.AppointmentDate DESC";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@ProfileID", profileId);

                using var reader = cmd.ExecuteReader();

                string baseUrl = GetBaseUrl();

                while (reader.Read())
                {
                    string img = reader["ResultImage"]?.ToString() ?? "";
                    List<string> images = new();

                    if (!string.IsNullOrEmpty(img))
                        images.Add($"{baseUrl}/result-images/{img}");

                    result.Add(new
                    {
                        AppointmentID = reader["AppointmentID"],
                        AppointmentDate = reader["AppointmentDate"]?.ToString(),
                        SpecialtyName = reader["SpecialtyName"],
                        DoctorName = reader["DoctorName"],
                        Room = reader["Room"],
                        Diagnosis = reader["Diagnosis"],
                        Prescription = reader["Prescription"],
                        ResultText = reader["ResultText"],
                        ResultImages = images
                    });
                }

                return Ok(result);
            }
            catch (Exception ex)
            {
                return StatusCode(500, "MySQL Error: " + ex.Message);
            }
        }

        // =======================================================
        // 2️⃣ GET CHI TIẾT 1 LẦN KHÁM
        // =======================================================
        [HttpGet("visit/{appointmentId}")]
        public IActionResult GetVisitDetail(int appointmentId)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
                    SELECT 
                        a.*,
                        r.Diagnosis,
                        r.Prescription,
                        r.ResultText,
                        r.ResultImage
                    FROM appointments a
                    LEFT JOIN results r ON a.AppointmentID = r.AppointmentID
                    WHERE a.AppointmentID = @AppointmentID";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@AppointmentID", appointmentId);

                using var reader = cmd.ExecuteReader();

                string baseUrl = GetBaseUrl();
                List<string> images = new();

                // Tạm giữ dữ liệu chính
                string? appointmentDate = null;
                string? specialty = null;
                string? doctor = null;
                string? room = null;
                string? diagnosis = null;
                string? prescription = null;
                string? resultText = null;

                while (reader.Read())
                {
                    appointmentDate ??= reader["AppointmentDate"]?.ToString();
                    specialty ??= reader["SpecialtyName"]?.ToString();
                    doctor ??= reader["DoctorName"]?.ToString();
                    room ??= reader["Room"]?.ToString();
                    diagnosis ??= reader["Diagnosis"]?.ToString();
                    prescription ??= reader["Prescription"]?.ToString();
                    resultText ??= reader["ResultText"]?.ToString();

                    string imgFile = reader["ResultImage"]?.ToString() ?? "";

                    if (!string.IsNullOrWhiteSpace(imgFile))
                    {
                        string url = $"{baseUrl}/result-images/{imgFile}";
                        images.Add(url);

                        Console.WriteLine("ADD IMAGE => " + url);
                    }
                    else
                    {
                        Console.WriteLine("IMG EMPTY for appointment " + appointmentId);
                    }
                }

                // Tạo object sau khi đã có hình đầy đủ
                var data = new
                {
                    AppointmentID = appointmentId,
                    AppointmentDate = appointmentDate,
                    SpecialtyName = specialty,
                    DoctorName = doctor,
                    Room = room,
                    Diagnosis = diagnosis,
                    Prescription = prescription,
                    ResultText = resultText,
                    ResultImages = images
                };

                return Ok(data);
            }
            catch (Exception ex)
            {
                return StatusCode(500, "MySQL Error: " + ex.Message);
            }
        }
    }
}
