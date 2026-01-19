using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System;
using System.Collections.Generic;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AppointmentsController : ControllerBase
    {
        private readonly Database _db;

        public AppointmentsController(Database db)
        {
            _db = db;
        }

        // ============================================
        // GET: api/appointments/doctor/{doctorId}
        // ============================================
        [HttpGet("doctor/{doctorId}")]
        public IActionResult GetByDoctor(int doctorId)
        {
            var appointments = new List<object>();

            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = @"
                        SELECT 
                            a.AppointmentID,
                            a.UserID,
                            a.ProfileID,
                            pp.FirstName,
                            pp.LastName,
                            a.ScheduleID,
                            a.AppointmentDate,
                            a.ResultDate,
                            a.Note,
                            d.FullName AS DoctorName
                        FROM appointments a
                        INNER JOIN doctor_schedules ds ON a.ScheduleID = ds.ScheduleID
                        INNER JOIN doctors d ON ds.DoctorID = d.DoctorID
                        INNER JOIN patient_profiles pp ON a.ProfileID = pp.ProfileID
                        WHERE ds.DoctorID = @doctorId
                        ORDER BY a.AppointmentDate DESC;
                    ";

                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@doctorId", doctorId);

                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                int appointmentId = reader.GetInt32("AppointmentID");
                                DateTime appointmentDate = reader.GetDateTime("AppointmentDate");

                                DateTime? resultDate = reader["ResultDate"] == DBNull.Value
                                    ? null
                                    : Convert.ToDateTime(reader["ResultDate"]);

                                string patientName = $"{reader["LastName"]} {reader["FirstName"]}";
                                string status = CalculateStatus(appointmentId, appointmentDate);

                                appointments.Add(new
                                {
                                    AppointmentID = appointmentId,
                                    UserID = reader.GetInt32("UserID"),
                                    ProfileID = reader["ProfileID"].ToString(),
                                    PatientName = patientName,
                                    ScheduleID = reader.GetInt32("ScheduleID"),
                                    AppointmentDate = appointmentDate,
                                    ResultDate = resultDate,
                                    Status = status,
                                    Note = reader["Note"]?.ToString() ?? "",
                                    DoctorName = reader["DoctorName"].ToString()
                                });
                            }
                        }
                    }
                }

                return Ok(appointments);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Lỗi hệ thống: {ex.Message}");
            }
        }

        // ============================================
        // GET: api/appointments/{id}
        // ============================================
        [HttpGet("{id}")]
        public IActionResult GetById(int id)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = @"
                        SELECT 
                            a.AppointmentID,
                            a.UserID,
                            a.ProfileID,
                            pp.FirstName,
                            pp.LastName,
                            a.ScheduleID,
                            a.AppointmentDate,
                            a.ResultDate,
                            a.Note
                        FROM appointments a
                        INNER JOIN patient_profiles pp ON a.ProfileID = pp.ProfileID
                        WHERE a.AppointmentID = @id";

                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@id", id);

                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int appointmentId = reader.GetInt32("AppointmentID");
                                DateTime appointmentDate = reader.GetDateTime("AppointmentDate");

                                DateTime? resultDate = reader["ResultDate"] == DBNull.Value
                                    ? null
                                    : Convert.ToDateTime(reader["ResultDate"]);

                                string patientName = $"{reader["LastName"]} {reader["FirstName"]}";
                                string status = CalculateStatus(appointmentId, appointmentDate);

                                return Ok(new
                                {
                                    AppointmentID = appointmentId,
                                    UserID = reader.GetInt32("UserID"),
                                    ProfileID = reader["ProfileID"].ToString(),
                                    PatientName = patientName,
                                    ScheduleID = reader.GetInt32("ScheduleID"),
                                    AppointmentDate = appointmentDate,
                                    ResultDate = resultDate,
                                    Status = status,
                                    Note = reader["Note"]?.ToString() ?? ""
                                });
                            }
                        }
                    }
                }

                return NotFound(new { message = "Không tìm thấy lịch khám!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Lỗi hệ thống: {ex.Message}");
            }
        }

        // ============================
        // POST: Chỉ set ngày trả kết quả
        // ============================
        [HttpPost("SetResultDate")]
        public IActionResult SetResultDate([FromForm] int AppointmentID, [FromForm] DateTime ResultDate)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    // ==============================
                    // 1️⃣ Cập nhật bảng appointments
                    // ==============================
                    string updateAppointment = @"
                UPDATE appointments 
                SET 
                    ResultDate = @ResultDate,
                    Status = 'Examined'
                WHERE AppointmentID = @AppointmentID";

                    using (var cmd = new MySqlCommand(updateAppointment, conn))
                    {
                        cmd.Parameters.AddWithValue("@AppointmentID", AppointmentID);
                        cmd.Parameters.AddWithValue("@ResultDate", ResultDate);

                        int rows = cmd.ExecuteNonQuery();
                        if (rows == 0)
                            return NotFound(new { success = false, message = "Không tìm thấy lịch khám!" });
                    }

                    // ==============================
                    // 2️⃣ Cập nhật bảng booking 
                    //     (nếu đang paid → chuyển examined)
                    // ==============================
                    string updateBooking = @"
                UPDATE booking
                SET Status = 'examined'
                WHERE AppointmentID = @AppointmentID
                  AND Status = 'paid'";

                    using (var cmd2 = new MySqlCommand(updateBooking, conn))
                    {
                        cmd2.Parameters.AddWithValue("@AppointmentID", AppointmentID);
                        cmd2.ExecuteNonQuery();
                    }

                    return Ok(new
                    {
                        success = true,
                        message = "Đã trả kết quả & cập nhật trạng thái khám!"
                    });
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = "Lỗi khi trả kết quả",
                    error = ex.Message
                });
            }
        }

        // ============================
        // 🔥 HÀM XÁC ĐỊNH TRẠNG THÁI
        // ============================
        private string CalculateStatus(int appointmentId, DateTime appointmentDate)
        {
            if (DateTime.Now < appointmentDate)
                return "Chưa khám";

            if (!HasMedicalResult(appointmentId))
                return "Chưa trả kết quả";

            return "Đã trả kết quả"; // <-- ĐÃ SỬA 
        }

        // ============================
        // 🔍 KIỂM TRA CÓ KẾT QUẢ CHƯA?
        // ============================
        private bool HasMedicalResult(int appointmentId)
        {
            using (var conn = _db.GetConnection())
            {
                conn.Open();

                string query = @"SELECT COUNT(*) 
                                 FROM Results
                                 WHERE AppointmentID = @id";

                using (var cmd = new MySqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@id", appointmentId);
                    int count = Convert.ToInt32(cmd.ExecuteScalar());
                    return count > 0;
                }
            }
        }
    }
}