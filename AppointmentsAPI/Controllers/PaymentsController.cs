using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class PaymentsController : ControllerBase
    {
        private readonly Database _db;

        public PaymentsController(Database db)
        {
            _db = db;
        }

        [HttpPost("create")]
        public IActionResult CreatePayment([FromBody] PaymentRequest req)
        {
            // =============================
            // VALIDATION
            // =============================
            if (req == null ||
                req.AppointmentID <= 0 ||
                req.UserID <= 0)
            {
                return BadRequest("Thiếu dữ liệu bắt buộc.");
            }

            if (req.Amount <= 0)
                return BadRequest("Số tiền không hợp lệ.");

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // =============================
                // 1) Insert vào bảng payments
                // =============================
                string insertPayment = @"
                    INSERT INTO payments
                    (AppointmentID, BookingID, UserID, Amount, Method, TransactionID, Status)
                    VALUES
                    (@AppointmentID, @BookingID, @UserID, @Amount, @Method, @TransactionID, 'Success')";

                long paymentId = 0;

                using (var cmd = new MySqlCommand(insertPayment, conn))
                {
                    cmd.Parameters.AddWithValue("@AppointmentID", req.AppointmentID);

                    // BookingID có thể null
                    if (req.BookingID.HasValue)
                        cmd.Parameters.AddWithValue("@BookingID", req.BookingID);
                    else
                        cmd.Parameters.AddWithValue("@BookingID", DBNull.Value);

                    cmd.Parameters.AddWithValue("@UserID", req.UserID);
                    cmd.Parameters.AddWithValue("@Amount", req.Amount);
                    cmd.Parameters.AddWithValue("@Method", req.Method ?? "PayPal");
                    cmd.Parameters.AddWithValue("@TransactionID", req.TransactionID ?? "");

                    cmd.ExecuteNonQuery();
                    paymentId = cmd.LastInsertedId;
                }

                // =============================
                // 2) UPDATE bảng booking (nếu có BookingID)
                // =============================
                if (req.BookingID.HasValue)
                {
                    string updateBooking = @"
                        UPDATE booking
                        SET Status = 'paid',
                            TransactionID = @TransactionID
                        WHERE BookingID = @BookingID";

                    using (var cmd = new MySqlCommand(updateBooking, conn))
                    {
                        cmd.Parameters.AddWithValue("@TransactionID", req.TransactionID ?? "");
                        cmd.Parameters.AddWithValue("@BookingID", req.BookingID);
                        cmd.ExecuteNonQuery();
                    }
                }

                // =============================
                // 3) UPDATE bảng appointments – set Paid Info
                // =============================
                string updateAppointment = @"
                    UPDATE appointments
                    SET PaymentMethod = @Method,
                        TransactionID = @TransactionID
                    WHERE AppointmentID = @AppointmentID";

                using (var cmd = new MySqlCommand(updateAppointment, conn))
                {
                    cmd.Parameters.AddWithValue("@Method", req.Method ?? "PayPal");
                    cmd.Parameters.AddWithValue("@TransactionID", req.TransactionID ?? "");
                    cmd.Parameters.AddWithValue("@AppointmentID", req.AppointmentID);
                    cmd.ExecuteNonQuery();
                }

                // =============================
                // RESPONSE
                // =============================
                return Ok(new
                {
                    success = true,
                    message = "Thanh toán thành công!",
                    paymentId,
                    appointmentId = req.AppointmentID,
                    bookingId = req.BookingID
                });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"Lỗi MySQL: {ex.Message}");
            }
        }
    }
}
