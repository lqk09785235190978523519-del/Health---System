using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class BookingController : ControllerBase
    {
        private readonly Database _db;

        public BookingController(Database db)
        {
            _db = db;
        }

        [HttpPost("create")]
        public IActionResult CreateBooking([FromBody] BookingRequest req)
        {
            if (req == null ||
                req.UserID <= 0 ||
                string.IsNullOrWhiteSpace(req.ProfileID) ||
                req.ScheduleID <= 0 ||
                req.TimeSlotID <= 0)
            {
                return BadRequest("Thiếu dữ liệu.");
            }

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // ============================================
                // A) Kiểm tra ProfileID tồn tại
                // ============================================
                string checkProfile = @"SELECT COUNT(*) FROM patient_profiles WHERE ProfileID = @ProfileID";
                using (var cmdProfile = new MySqlCommand(checkProfile, conn))
                {
                    cmdProfile.Parameters.AddWithValue("@ProfileID", req.ProfileID);
                    int exists = Convert.ToInt32(cmdProfile.ExecuteScalar());
                    if (exists == 0)
                        return BadRequest("ProfileID không tồn tại.");
                }

                // ============================================
                // B) Kiểm tra TimeSlot còn chỗ
                // ============================================
                string checkSlot = @"
            SELECT CurrentPatients, MaxPatients
            FROM doctor_time_slots
            WHERE TimeSlotID = @TimeSlotID";

                using (var cmdSlot = new MySqlCommand(checkSlot, conn))
                {
                    cmdSlot.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);
                    using var r = cmdSlot.ExecuteReader();
                    if (r.Read())
                    {
                        if (Convert.ToInt32(r["CurrentPatients"]) >= Convert.ToInt32(r["MaxPatients"]))
                            return BadRequest("Khung giờ đã đầy.");
                    }
                }

                // ============================================
                // C) Lấy thông tin bác sĩ + chuyên khoa
                // ============================================
                string infoQuery = @"
            SELECT d.FullName AS DoctorName,
                   d.Room,
                   dp.DepartmentName AS SpecialtyName,
                   dp.Price,
                   ts.StartTime,
                   ts.EndTime
            FROM doctor_schedules ds
            JOIN doctors d ON d.DoctorID = ds.DoctorID
            JOIN departments dp ON dp.DepartmentID = ds.DepartmentID
            JOIN doctor_time_slots ts ON ts.TimeSlotID = @TimeSlotID
            WHERE ds.ScheduleID = @ScheduleID";

                string doctorName = "";
                string room = "";
                string specialtyName = "";
                int price = 0;
                string startTime = "";
                string endTime = "";

                using (var cmdInfo = new MySqlCommand(infoQuery, conn))
                {
                    cmdInfo.Parameters.AddWithValue("@ScheduleID", req.ScheduleID);
                    cmdInfo.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);

                    using var r2 = cmdInfo.ExecuteReader();
                    if (r2.Read())
                    {
                        doctorName = r2["DoctorName"].ToString();
                        room = r2["Room"].ToString();
                        specialtyName = r2["SpecialtyName"].ToString();
                        price = Convert.ToInt32(r2["Price"]);
                        startTime = r2["StartTime"].ToString();
                        endTime = r2["EndTime"].ToString();
                    }
                }

                // ============================================
                // D) INSERT Appointment
                // ============================================
                string insertApp = @"
            INSERT INTO appointments
            (UserID, ProfileID, ScheduleID, SpecialtyName, DoctorName, Room,
             AppointmentDate, TimeSlotID, Price, Status, Note)
            VALUES
            (@UserID, @ProfileID, @ScheduleID, @SpecialtyName, @DoctorName, @Room,
             @AppointmentDate, @TimeSlotID, @Price, 'NotExamined', @Note)";

                long appointmentId = 0;

                using (var cmdApp = new MySqlCommand(insertApp, conn))
                {
                    cmdApp.Parameters.AddWithValue("@UserID", req.UserID);
                    cmdApp.Parameters.AddWithValue("@ProfileID", req.ProfileID);
                    cmdApp.Parameters.AddWithValue("@ScheduleID", req.ScheduleID);
                    cmdApp.Parameters.AddWithValue("@SpecialtyName", specialtyName);
                    cmdApp.Parameters.AddWithValue("@DoctorName", doctorName);
                    cmdApp.Parameters.AddWithValue("@Room", room);
                    cmdApp.Parameters.AddWithValue("@AppointmentDate", req.BookingDate);
                    cmdApp.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);
                    cmdApp.Parameters.AddWithValue("@Price", price);
                    cmdApp.Parameters.AddWithValue("@Note", req.Note ?? "");

                    cmdApp.ExecuteNonQuery();
                    appointmentId = cmdApp.LastInsertedId;
                }

                // ============================================
                // E) INSERT Booking
                // ============================================
                string insertBooking = @"
                INSERT INTO booking
                    (UserID, ProfileID, ScheduleID, TimeSlotID, BookingDate, Note, Status,
                    AppointmentID, SpecialtyName, DoctorName, Room, Price, StartTime, EndTime, TransactionID)
                    VALUES
                    (@UserID, @ProfileID, @ScheduleID, @TimeSlotID, @BookingDate, @Note, 'unpaid',
                    @AppointmentID, @SpecialtyName, @DoctorName, @Room, @Price, @StartTime, @EndTime, @TransactionID)";

                long bookingId = 0;

                using (var cmdBooking = new MySqlCommand(insertBooking, conn))
                {
                    cmdBooking.Parameters.AddWithValue("@UserID", req.UserID);
                    cmdBooking.Parameters.AddWithValue("@ProfileID", req.ProfileID);
                    cmdBooking.Parameters.AddWithValue("@ScheduleID", req.ScheduleID);
                    cmdBooking.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);
                    cmdBooking.Parameters.AddWithValue("@BookingDate", req.BookingDate);
                    cmdBooking.Parameters.AddWithValue("@Note", req.Note ?? "");
                    cmdBooking.Parameters.AddWithValue("@AppointmentID", appointmentId);
                    cmdBooking.Parameters.AddWithValue("@SpecialtyName", specialtyName);
                    cmdBooking.Parameters.AddWithValue("@DoctorName", doctorName);
                    cmdBooking.Parameters.AddWithValue("@Room", room);
                    cmdBooking.Parameters.AddWithValue("@Price", price);
                    cmdBooking.Parameters.AddWithValue("@StartTime", startTime);
                    cmdBooking.Parameters.AddWithValue("@EndTime", endTime);
                    cmdBooking.Parameters.AddWithValue("@TransactionID", req.TransactionID);

                    cmdBooking.ExecuteNonQuery();
                    bookingId = cmdBooking.LastInsertedId;
                }

                // ============================================
                // F) UPDATE CurrentPatients của TimeSlot
                // ============================================
                string updateSlot = @"
            UPDATE doctor_time_slots
            SET CurrentPatients = CurrentPatients + 1
            WHERE TimeSlotID = @TimeSlotID";

                using (var cmdUpdate = new MySqlCommand(updateSlot, conn))
                {
                    cmdUpdate.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);
                    cmdUpdate.ExecuteNonQuery();
                }

                // ============================================
                // G) UPDATE CurrentPatients của Schedule
                // ============================================
                string updateSchedule = @"
            UPDATE doctor_schedules
            SET CurrentPatients = CurrentPatients + 1
            WHERE ScheduleID = @ScheduleID";

                using (var cmdUpdate2 = new MySqlCommand(updateSchedule, conn))
                {
                    cmdUpdate2.Parameters.AddWithValue("@ScheduleID", req.ScheduleID);
                    cmdUpdate2.ExecuteNonQuery();
                }

                // ============================================
                // H) TÍNH STT KHÁM (DYNAMIC)
                // ============================================
                string sttQuery = @"
            SELECT COUNT(*) 
            FROM booking
            WHERE TimeSlotID = @TimeSlotID
              AND Status != 'cancelled'";

                int stt = 0;

                using (var cmdSTT = new MySqlCommand(sttQuery, conn))
                {
                    cmdSTT.Parameters.AddWithValue("@TimeSlotID", req.TimeSlotID);
                    stt = Convert.ToInt32(cmdSTT.ExecuteScalar());
                }

                // ============================================
                // I) TRẢ VỀ KẾT QUẢ
                // ============================================
                return Ok(new
                {
                    success = true,
                    bookingId,
                    appointmentId,
                    stt // thêm vào
                });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        [HttpGet("list/{userId}")]
        public IActionResult GetBookingList(int userId)
        {
            if (userId <= 0) return BadRequest("UserID không hợp lệ.");

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
            SELECT 
                b.BookingID,
                b.ProfileID,
                b.ScheduleID,
                b.TimeSlotID,
                b.BookingDate,
                b.Note,
                b.Status,
                b.AppointmentID,
                b.SpecialtyName,
                b.DoctorName,
                b.Room,
                b.Price,
                b.StartTime,
                b.EndTime,
                b.CreatedAt
            FROM booking b
            WHERE b.UserID = @UserID
            ORDER BY b.CreatedAt DESC";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userId);

                using var reader = cmd.ExecuteReader();

                var list = new List<object>();
                while (reader.Read())
                {
                    list.Add(new
                    {
                        BookingID = reader["BookingID"],
                        ProfileID = reader["ProfileID"],
                        ScheduleID = reader["ScheduleID"],
                        TimeSlotID = reader["TimeSlotID"],
                        BookingDate = reader["BookingDate"].ToString(),
                        Note = reader["Note"],
                        Status = reader["Status"],
                        AppointmentID = reader["AppointmentID"],
                        SpecialtyName = reader["SpecialtyName"],
                        DoctorName = reader["DoctorName"],
                        Room = reader["Room"],
                        Price = reader["Price"],
                        StartTime = reader["StartTime"],
                        EndTime = reader["EndTime"],
                        CreatedAt = reader["CreatedAt"]
                    });
                }

                return Ok(list);
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        [HttpGet("detail/{bookingId}")]
        public IActionResult GetBookingDetail(int bookingId)
        {
            if (bookingId <= 0) return BadRequest("BookingID không hợp lệ.");

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
            SELECT 
                b.BookingID,
                b.UserID,
                b.ProfileID,
                b.ScheduleID,
                b.TimeSlotID,
                b.BookingDate,
                b.Note,
                b.Status,
                b.AppointmentID,
                b.SpecialtyName,
                b.DoctorName,
                b.Room,
                b.Price,
                b.StartTime,
                b.EndTime,
                b.CreatedAt
            FROM booking b
            WHERE b.BookingID = @BookingID
            LIMIT 1";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@BookingID", bookingId);

                using var reader = cmd.ExecuteReader();

                if (!reader.Read())
                    return NotFound("Không tìm thấy booking.");

                return Ok(new
                {
                    BookingID = reader["BookingID"],
                    UserID = reader["UserID"],
                    ProfileID = reader["ProfileID"],
                    ScheduleID = reader["ScheduleID"],
                    TimeSlotID = reader["TimeSlotID"],
                    BookingDate = reader["BookingDate"].ToString(),
                    Note = reader["Note"],
                    Status = reader["Status"],
                    AppointmentID = reader["AppointmentID"],
                    SpecialtyName = reader["SpecialtyName"],
                    DoctorName = reader["DoctorName"],
                    Room = reader["Room"],
                    Price = reader["Price"],
                    StartTime = reader["StartTime"],
                    EndTime = reader["EndTime"],
                    CreatedAt = reader["CreatedAt"]
                });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        // ===============================================
        // 1️⃣ API LỌC DANH SÁCH PHIẾU ĐĂNG KÝ KHÁM
        // ===============================================
        [HttpGet("filter")]
        public IActionResult FilterBookings(
    int userId,
    string status,
    string? profileId = "all",
    string? from = null,
    string? to = null,
    string sort = "newest"
)
        {
            if (userId <= 0) return BadRequest("UserID không hợp lệ.");

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // =============================
                // SELECT FULL INFO + PROFILE + STT
                // =============================
                string query = @"
    SELECT 
        b.BookingID,
        b.ProfileID,

        -- 🔥 Tạo full name đúng
        CONCAT(p.LastName, ' ', p.FirstName) AS PatientName,

        b.ScheduleID,
        b.TimeSlotID,
        b.BookingDate,
        b.Note,
        b.Status,
        b.AppointmentID,
        b.SpecialtyName,
        b.DoctorName,
        b.Room,
        b.Price,
        b.StartTime,
        b.EndTime,
        b.CreatedAt,

        -- 🔥 Tính STT theo thứ tự đặt
        (
            SELECT COUNT(*) 
            FROM booking b2
            WHERE b2.TimeSlotID = b.TimeSlotID
              AND b2.BookingID <= b.BookingID
              AND b2.Status != 'cancelled'
        ) AS STT
    FROM booking b
    JOIN patient_profiles p ON p.ProfileID = b.ProfileID
    WHERE b.UserID = @UserID
      AND b.Status = @Status
";

                if (!string.IsNullOrEmpty(profileId) && profileId != "all")
                    query += " AND b.ProfileID = @ProfileID";

                if (!string.IsNullOrEmpty(from))
                    query += " AND DATE(b.BookingDate) >= @FromDate";

                if (!string.IsNullOrEmpty(to))
                    query += " AND DATE(b.BookingDate) <= @ToDate";

                if (sort == "oldest") query += " ORDER BY b.CreatedAt ASC";
                else query += " ORDER BY b.CreatedAt DESC";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userId);
                cmd.Parameters.AddWithValue("@Status", status);

                if (!string.IsNullOrEmpty(profileId) && profileId != "all")
                    cmd.Parameters.AddWithValue("@ProfileID", profileId);

                if (!string.IsNullOrEmpty(from))
                    cmd.Parameters.AddWithValue("@FromDate", from);

                if (!string.IsNullOrEmpty(to))
                    cmd.Parameters.AddWithValue("@ToDate", to);

                using var r = cmd.ExecuteReader();
                var list = new List<object>();

                while (r.Read())
                {
                    list.Add(new
                    {
                        bookingId = r["BookingID"],
                        profileId = r["ProfileID"],
                        fullName = r["PatientName"],
                        scheduleId = r["ScheduleID"],
                        timeSlotId = r["TimeSlotID"],

                        bookingDate = r["BookingDate"].ToString(),
                        note = r["Note"],
                        status = r["Status"],
                        appointmentId = r["AppointmentID"],

                        specialtyName = r["SpecialtyName"],
                        doctorName = r["DoctorName"],
                        room = r["Room"],
                        price = r["Price"],
                        startTime = r["StartTime"],
                        endTime = r["EndTime"],
                        createdAt = r["CreatedAt"],

                        stt = r["STT"],   // ⭐ VERY IMPORTANT
                    });
                }

                return Ok(list);
            }
            catch (Exception ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        [HttpPost("cancel/{bookingId}")]
        public IActionResult CancelBooking(int bookingId)
        {
            if (bookingId <= 0)
                return BadRequest(new { success = false, message = "BookingID không hợp lệ." });

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // Start transaction
                using var tran = conn.BeginTransaction();

                // 1) Lấy booking (với dữ liệu thời gian đầy đủ)
                string query = @"SELECT BookingID, AppointmentID, UserID, Price, BookingDate, StartTime, Status
                         FROM booking WHERE BookingID = @BookingID LIMIT 1";

                using (var cmd = new MySqlCommand(query, conn, tran))
                {
                    cmd.Parameters.AddWithValue("@BookingID", bookingId);
                    using var r = cmd.ExecuteReader();

                    if (!r.Read())
                    {
                        r.Close();
                        tran.Rollback();
                        return BadRequest(new { success = false, message = "Không tìm thấy phiếu khám." });
                    }

                    // Check current status
                    var status = r["Status"]?.ToString() ?? "";
                    if (status == "cancelled")
                    {
                        r.Close();
                        tran.Rollback();
                        return BadRequest(new { success = false, message = "Phiếu này đã bị hủy trước đó." });
                    }
                    if (status == "examined")
                    {
                        r.Close();
                        tran.Rollback();
                        return BadRequest(new { success = false, message = "Phiếu đã được khám, không thể hủy." });
                    }

                    // Build booking date-time: BookingDate + StartTime (if StartTime available)
                    DateTime bookingDateTime;
                    var bookingDateStr = r["BookingDate"]?.ToString();
                    var startTimeObj = r["StartTime"];
                    if (!string.IsNullOrEmpty(bookingDateStr))
                    {
                        DateTime bDate = DateTime.Parse(bookingDateStr);

                        if (startTimeObj != DBNull.Value && startTimeObj != null)
                        {
                            // StartTime could be "07:30:00"
                            TimeSpan ts;
                            if (TimeSpan.TryParse(startTimeObj.ToString(), out ts))
                            {
                                bookingDateTime = bDate.Date + ts;
                            }
                            else
                            {
                                // fallback: use midnight of booking date
                                bookingDateTime = bDate.Date;
                            }
                        }
                        else
                        {
                            bookingDateTime = bDate.Date;
                        }
                    }
                    else
                    {
                        r.Close();
                        tran.Rollback();
                        return BadRequest(new { success = false, message = "Dữ liệu ngày khám không hợp lệ." });
                    }

                    // If bookingDateTime already passed -> cannot cancel
                    var now = DateTime.Now;
                    TimeSpan diff = bookingDateTime - now;
                    double hours = diff.TotalHours;

                    if (hours < 0)
                    {
                        r.Close();
                        tran.Rollback();
                        return BadRequest(new { success = false, message = "Không thể hủy: giờ khám đã qua." });
                    }

                    // Parse other fields
                    int appointmentId = r["AppointmentID"] == DBNull.Value ? 0 : Convert.ToInt32(r["AppointmentID"]);
                    int userId = r["UserID"] == DBNull.Value ? 0 : Convert.ToInt32(r["UserID"]);
                    int price = r["Price"] == DBNull.Value ? 0 : Convert.ToInt32(r["Price"]);

                    r.Close();

                    // Decide refund
                    decimal refundRate = 0m;
                    if (hours >= 24) refundRate = 0.5m;
                    else if (hours >= 12) refundRate = 0.3m;
                    else
                    {
                        tran.Rollback();
                        return BadRequest(new
                        {
                            success = false,
                            message = "Không thể hủy trong vòng 12 giờ trước giờ khám."
                        });
                    }

                    decimal refundAmount = Math.Round(price * refundRate, 0);

                    // 2) Update booking status -> cancelled
                    string updateBooking = "UPDATE booking SET Status = 'cancelled' WHERE BookingID = @BookingID";
                    using (var cmd2 = new MySqlCommand(updateBooking, conn, tran))
                    {
                        cmd2.Parameters.AddWithValue("@BookingID", bookingId);
                        cmd2.ExecuteNonQuery();
                    }

                    // 3) Update appointment status -> Cancelled (if appointment exists)
                    if (appointmentId > 0)
                    {
                        string updateApp = "UPDATE appointments SET Status = 'Cancelled' WHERE AppointmentID = @AppointmentID";
                        using (var cmd3 = new MySqlCommand(updateApp, conn, tran))
                        {
                            cmd3.Parameters.AddWithValue("@AppointmentID", appointmentId);
                            cmd3.ExecuteNonQuery();
                        }
                    }

                    // 4) Insert refunds record
                    string insertRefund = @"
                INSERT INTO refunds 
                (BookingID, AppointmentID, UserID, RefundAmount, RefundRate, RefundDate)
                VALUES
                (@BookingID, @AppointmentID, @UserID, @RefundAmount, @RefundRate, NOW())";

                    using (var cmd4 = new MySqlCommand(insertRefund, conn, tran))
                    {
                        cmd4.Parameters.AddWithValue("@BookingID", bookingId);
                        cmd4.Parameters.AddWithValue("@AppointmentID", appointmentId);
                        cmd4.Parameters.AddWithValue("@UserID", userId);
                        cmd4.Parameters.AddWithValue("@RefundAmount", refundAmount);
                        cmd4.Parameters.AddWithValue("@RefundRate", refundRate);
                        cmd4.ExecuteNonQuery();
                    }

                    // Commit transaction
                    tran.Commit();

                    return Ok(new
                    {
                        success = true,
                        message = "Hủy lịch thành công.",
                        refundAmount,
                        refundRate
                    });
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi hệ thống khi hủy lịch.", error = ex.Message });
            }
        }

        [HttpGet("list-by-status")]
        public IActionResult GetBookingByStatus(int userId, string status)
        {
            if (userId <= 0) return BadRequest("UserID không hợp lệ.");

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
            SELECT 
                b.BookingID,
                b.ProfileID,
                b.ScheduleID,
                b.TimeSlotID,
                b.BookingDate,
                b.Note,
                b.Status,
                b.AppointmentID,
                b.SpecialtyName,
                b.DoctorName,
                b.Room,
                b.Price,
                b.StartTime,
                b.EndTime,
                b.CreatedAt
            FROM booking b
            WHERE b.UserID = @UserID 
              AND b.Status = @Status
            ORDER BY b.CreatedAt DESC";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userId);
                cmd.Parameters.AddWithValue("@Status", status);

                using var reader = cmd.ExecuteReader();

                var list = new List<object>();
                while (reader.Read())
                {
                    list.Add(new
                    {
                        BookingID = reader["BookingID"],
                        ProfileID = reader["ProfileID"],
                        ScheduleID = reader["ScheduleID"],
                        TimeSlotID = reader["TimeSlotID"],
                        BookingDate = reader["BookingDate"].ToString(),
                        Note = reader["Note"],
                        Status = reader["Status"],
                        AppointmentID = reader["AppointmentID"],
                        SpecialtyName = reader["SpecialtyName"],
                        DoctorName = reader["DoctorName"],
                        Room = reader["Room"],
                        Price = reader["Price"],
                        StartTime = reader["StartTime"],
                        EndTime = reader["EndTime"],
                        CreatedAt = reader["CreatedAt"]
                    });
                }

                return Ok(list);
            }
            catch (Exception ex)
            {
                return StatusCode(500, ex.Message);
            }
        }


        [HttpGet("profiles/{userId}")]
public IActionResult GetProfiles(int userId)
{
    using var conn = _db.GetConnection();
    conn.Open();

            string q = @"
    SELECT 
        ProfileID,
        CONCAT(LastName, ' ', FirstName) AS FullName
    FROM patient_profiles 
    WHERE UserID = @UserID";
            using var cmd = new MySqlCommand(q, conn);
    cmd.Parameters.AddWithValue("@UserID", userId);

    var list = new List<object>();
    using var r = cmd.ExecuteReader();
    while (r.Read())
    {
        list.Add(new
        {
            ProfileID = r["ProfileID"],
            FullName = r["FullName"]
        });
    }

    return Ok(list);
}


    }
}
