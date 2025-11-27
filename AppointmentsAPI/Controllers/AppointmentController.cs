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

        // ============================
        // GET: api/appointments
        // ============================
        [HttpGet]
        public IActionResult GetAll()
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
                       u.FullName AS UserName,
                       a.ScheduleID,
                       a.AppointmentDate,
                       a.ResultDate,
                       a.Note
                       FROM appointments a
                       INNER JOIN users u ON a.UserID = u.UserID
                       ORDER BY a.AppointmentDate DESC;";

                    using (var cmd = new MySqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            int appointmentId = reader.GetInt32("AppointmentID");
                            DateTime appointmentDate = reader.GetDateTime("AppointmentDate");

                            DateTime? resultDate = reader["ResultDate"] == DBNull.Value
                                ? (DateTime?)null
                                : Convert.ToDateTime(reader["ResultDate"]);

                            // 🔥 TÍNH TRẠNG THÁI CHUẨN
                            string status = CalculateStatus(appointmentId, appointmentDate);

                            appointments.Add(new
                            {
                                AppointmentID = appointmentId,
                                UserID = reader.GetInt32("UserID"),
                                UserName = reader["UserName"].ToString(),
                                ScheduleID = reader.GetInt32("ScheduleID"),
                                AppointmentDate = appointmentDate,
                                ResultDate = resultDate,
                                Status = status,
                                Note = reader["Note"]?.ToString() ?? ""
                            });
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
        // ============================
        // GET: api/appointments/{id}
        // ============================
        [HttpGet("{id}")]
        public IActionResult GetById(int id)
        {
            object appointment = null;

            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = @"
                     SELECT 
                        a.AppointmentID,
                        a.UserID,
                        u.FullName AS UserName,
                        a.ScheduleID,
                        a.AppointmentDate,
                        a.ResultDate,
                        a.Note
                     FROM appointments a
                     INNER JOIN users u ON a.UserID = u.UserID
                     WHERE a.AppointmentID = @id;";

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
                                    ? (DateTime?)null
                                    : Convert.ToDateTime(reader["ResultDate"]);

                                // 🔥 TÍNH TRẠNG THÁI CHUẨN
                                string status = CalculateStatus(appointmentId, appointmentDate);

                                appointment = new
                                {
                                    AppointmentID = appointmentId,
                                    UserID = reader.GetInt32("UserID"),
                                    UserName = reader["UserName"].ToString(),
                                    ScheduleID = reader.GetInt32("ScheduleID"),
                                    AppointmentDate = appointmentDate,
                                    ResultDate = resultDate,
                                    Status = status,
                                    Note = reader["Note"]?.ToString() ?? ""
                                };
                            }
                        }
                    }
                }

                if (appointment == null)
                    return NotFound(new { Message = "Không tìm thấy lịch khám!" });

                return Ok(appointment);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Lỗi hệ thống: {ex.Message}");
            }
        }

        // ============================
        // POST: Chỉ set ngày trả kết quả
        // ============================
        //[HttpPost("SetResultDate")]
        //public IActionResult SetResultDate([FromForm] int AppointmentID, [FromForm] DateTime ResultDate)
        //{
        //    try
        //    {
        //        using (var conn = _db.GetConnection())
        //        {
        //            conn.Open();

        //            string query = @"
        //                UPDATE appointments 
        //                SET ResultDate = @ResultDate
        //                WHERE AppointmentID = @AppointmentID";

        //            using (var cmd = new MySqlCommand(query, conn))
        //            {
        //                cmd.Parameters.AddWithValue("@AppointmentID", AppointmentID);
        //                cmd.Parameters.AddWithValue("@ResultDate", ResultDate);

        //                int rows = cmd.ExecuteNonQuery();
        //                if (rows > 0)
        //                    return Ok(new { message = "Trả kết quả thành công!" });

        //                return NotFound(new { message = "Không tìm thấy lịch khám!" });
        //            }
        //        }
        //    }
        //    catch (Exception ex)
        //    {
        //        return StatusCode(500, new { message = "Lỗi khi trả kết quả", error = ex.Message });
        //    }
        //}


        [HttpPost("SetResultDate")]
        public IActionResult SetResultDate([FromForm] int AppointmentID, [FromForm] DateTime ResultDate)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    // =============================
                    // 1) UPDATE appointments
                    // =============================
                    string updateAppointment = @"
                UPDATE appointments 
                SET ResultDate = @ResultDate,
                    Status = 'examined'
                WHERE AppointmentID = @AppointmentID";

                    using (var cmd = new MySqlCommand(updateAppointment, conn))
                    {
                        cmd.Parameters.AddWithValue("@AppointmentID", AppointmentID);
                        cmd.Parameters.AddWithValue("@ResultDate", ResultDate);

                        int rows = cmd.ExecuteNonQuery();
                        if (rows == 0)
                            return NotFound(new { message = "Không tìm thấy lịch khám!" });
                    }

                    // =============================
                    // 2) UPDATE booking
                    // =============================
                    string updateBooking = @"
                UPDATE booking
                SET Status = 'examined'
                WHERE AppointmentID = @AppointmentID";

                    using (var cmd2 = new MySqlCommand(updateBooking, conn))
                    {
                        cmd2.Parameters.AddWithValue("@AppointmentID", AppointmentID);
                        cmd2.ExecuteNonQuery();
                    }

                    return Ok(new
                    {
                        message = "Cập nhật trả kết quả & trạng thái thành công!",
                        appointmentId = AppointmentID,
                        newStatus = "examined"
                    });
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi khi trả kết quả", error = ex.Message });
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

            return "Đã trả kết quả";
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