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

        // Base URL cho Android emulator
        private string GetBaseUrl() => "http://10.0.2.2:7143";

        // =======================================================
        // 1️⃣ GET LIST VISITS
        // =======================================================
        [HttpGet("visits/{profileId}")]
        public IActionResult GetVisits(string profileId)
        {
            var result = new List<object>();
            string baseUrl = GetBaseUrl();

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
                        r.ResultImage,

                        (SELECT COUNT(*) 
                         FROM prescriptions p 
                         WHERE p.AppointmentID = a.AppointmentID) AS PrescriptionCount

                    FROM appointments a
                    LEFT JOIN results r ON r.AppointmentID = a.AppointmentID
                    WHERE a.ProfileID = @ProfileID
                    ORDER BY a.AppointmentDate DESC";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@ProfileID", profileId);

                using var reader = cmd.ExecuteReader();

                while (reader.Read())
                {
                    string img = reader["ResultImage"]?.ToString() ?? "";
                    List<string> imgs = new();

                    if (!string.IsNullOrEmpty(img))
                        imgs.Add($"{baseUrl}/result-images/{img}");

                    result.Add(new
                    {
                        AppointmentID = reader["AppointmentID"],
                        AppointmentDate = reader["AppointmentDate"],
                        SpecialtyName = reader["SpecialtyName"],
                        DoctorName = reader["DoctorName"],
                        Room = reader["Room"],
                        Diagnosis = reader["Diagnosis"],
                        ResultImages = imgs,
                        PrescriptionCount = reader["PrescriptionCount"]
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
        // 2️⃣ GET VISIT DETAIL (Gồm đơn thuốc đầy đủ)
        // =======================================================
        [HttpGet("visit/{appointmentId}")]
        public IActionResult GetVisitDetail(int appointmentId)
        {
            string baseUrl = GetBaseUrl();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // -------------------------
                // LẤY THÔNG TIN APPOINTMENT + RESULT
                // -------------------------
                string query = @"
                    SELECT 
                        a.*,
                        r.Diagnosis,
                        r.ResultText,
                        r.ResultImage
                    FROM appointments a
                    LEFT JOIN results r ON r.AppointmentID = a.AppointmentID
                    WHERE a.AppointmentID = @AppointmentID";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@AppointmentID", appointmentId);

                string? appointmentDate = null;
                string? specialty = null;
                string? doctor = null;
                string? room = null;
                string? diagnosis = null;
                string? resultText = null;
                List<string> images = new();

                using (var reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        appointmentDate = reader["AppointmentDate"]?.ToString();
                        specialty = reader["SpecialtyName"]?.ToString();
                        doctor = reader["DoctorName"]?.ToString();
                        room = reader["Room"]?.ToString();
                        diagnosis = reader["Diagnosis"]?.ToString();
                        resultText = reader["ResultText"]?.ToString();

                        string img = reader["ResultImage"]?.ToString() ?? "";
                        if (!string.IsNullOrEmpty(img))
                            images.Add($"{baseUrl}/result-images/{img}");
                    }
                }

                // -------------------------
                // LẤY ĐƠN THUỐC
                // -------------------------
                string queryPrescription = @"
                    SELECT 
                        p.PrescriptionID,
                        p.CreatedAt,
                        i.ItemID,
                        i.MedicineID,
                        m.MedicineName,
                        i.Quantity,
                        i.UsageTime
                    FROM prescriptions p
                    LEFT JOIN prescription_items i ON i.PrescriptionID = p.PrescriptionID
                    LEFT JOIN medicines m ON m.MedicineID = i.MedicineID
                    WHERE p.AppointmentID = @AppointmentID";

                using var cmd2 = new MySqlCommand(queryPrescription, conn);
                cmd2.Parameters.AddWithValue("@AppointmentID", appointmentId);

                List<object> prescriptionItems = new();
                int? prescriptionId = null;
                string? createdAt = null;

                using (var reader2 = cmd2.ExecuteReader())
                {
                    while (reader2.Read())
                    {
                        prescriptionId ??= Convert.ToInt32(reader2["PrescriptionID"]);
                        createdAt ??= reader2["CreatedAt"]?.ToString();

                        if (reader2["ItemID"] != DBNull.Value)
                        {
                            prescriptionItems.Add(new
                            {
                                ItemID = reader2["ItemID"],
                                MedicineID = reader2["MedicineID"],
                                MedicineName = reader2["MedicineName"],
                                Quantity = reader2["Quantity"],
                                UsageTime = reader2["UsageTime"]
                            });
                        }
                    }
                }

                var data = new
                {
                    AppointmentID = appointmentId,
                    AppointmentDate = appointmentDate,
                    SpecialtyName = specialty,
                    DoctorName = doctor,
                    Room = room,

                    Diagnosis = diagnosis,
                    ResultText = resultText,
                    ResultImages = images,

                    Prescription = prescriptionId == null ? null : new
                    {
                        PrescriptionID = prescriptionId,
                        CreatedAt = createdAt,
                        Items = prescriptionItems
                    }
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
