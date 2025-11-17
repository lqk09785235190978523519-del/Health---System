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
                            DateTime appointmentDate = reader.GetDateTime("AppointmentDate");
                            DateTime? resultDate = reader["ResultDate"] == DBNull.Value
                                ? (DateTime?)null
                                : Convert.ToDateTime(reader["ResultDate"]);

                            // ------------------------------
                            // TÍNH 4 TRẠNG THÁI TỰ ĐỘNG
                            // ------------------------------
                            string status;
                            if (resultDate != null)
                            {
                                status = "Đã trả kết quả";
                            }
                            else if (appointmentDate > DateTime.Now)
                            {
                                status = "Chưa khám";
                            }
                            else if (DateTime.Now > appointmentDate.AddDays(1))
                            {
                                status = "Chưa trả kết quả";
                            }
                            else
                            {
                                status = "Đang khám";
                            }

                            var item = new
                            {
                                AppointmentID = reader.GetInt32("AppointmentID"),
                                UserID = reader.GetInt32("UserID"),
                                UserName = reader["UserName"]?.ToString() ?? "",
                                ScheduleID = reader.GetInt32("ScheduleID"),
                                AppointmentDate = appointmentDate,
                                ResultDate = resultDate,
                                Status = status,
                                Note = reader["Note"]?.ToString() ?? ""
                            };

                            appointments.Add(item);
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
                                DateTime appointmentDate = reader.GetDateTime("AppointmentDate");
                                DateTime? resultDate = reader["ResultDate"] == DBNull.Value
                                    ? (DateTime?)null
                                    : Convert.ToDateTime(reader["ResultDate"]);

                                // ------------------------------
                                // TÍNH 4 TRẠNG THÁI TỰ ĐỘNG
                                // ------------------------------
                                string status;
                                if (resultDate != null)
                                {
                                    status = "Đã trả kết quả";
                                }
                                else if (appointmentDate > DateTime.Now)
                                {
                                    status = "Chưa khám";
                                }
                                else if (DateTime.Now > appointmentDate.AddDays(1))
                                {
                                    status = "Chưa trả kết quả";
                                }
                                else
                                {
                                    status = "Đang khám";
                                }

                                appointment = new
                                {
                                    AppointmentID = reader.GetInt32("AppointmentID"),
                                    UserID = reader.GetInt32("UserID"),
                                    UserName = reader["UserName"]?.ToString() ?? "",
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
        // POST: Set Result Date (Trả kết quả)
        // ============================
        [HttpPost("SetResultDate")]
        public IActionResult SetResultDate([FromForm] int AppointmentID, [FromForm] DateTime ResultDate)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = @"
                        UPDATE appointments 
                        SET ResultDate = @ResultDate
                        WHERE AppointmentID = @AppointmentID";

                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@AppointmentID", AppointmentID);
                        cmd.Parameters.AddWithValue("@ResultDate", ResultDate);

                        int rows = cmd.ExecuteNonQuery();
                        if (rows > 0)
                            return Ok(new { message = "Trả kết quả thành công!" });

                        return NotFound(new { message = "Không tìm thấy lịch khám!" });
                    }
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi khi trả kết quả", error = ex.Message });
            }
        }
    }
}