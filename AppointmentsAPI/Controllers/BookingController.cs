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
                    JOIN departments dp ON dp.DepartmentID = ds.DepartmentID     -- FIX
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
                // D) INSERT Appointment (Status = NotExamined)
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
                // E) INSERT Booking (Status = unpaid)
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

                return Ok(new
                {
                    success = true,
                    bookingId,
                    appointmentId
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

    }
}
