using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using System.Security.Cryptography;
using System.Text;
using AppointmentsAPI.Mode;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DoctorAuthController : ControllerBase
    {
        private readonly string _conn;

        public DoctorAuthController(IConfiguration config)
        {
            _conn = config.GetConnectionString("DefaultConnection");
        }

        [HttpPost("Login")]
        public IActionResult Login([FromBody] DoctorLoginRequest req)
        {
            if (req == null || string.IsNullOrWhiteSpace(req.Username) || string.IsNullOrWhiteSpace(req.Password))
                return BadRequest(new { message = "Thiếu username hoặc password!" });

            try
            {
                using (var conn = new MySqlConnection(_conn))
                {
                    conn.Open();

                    string query = @"
                SELECT DoctorID, FullName, PasswordHash 
                FROM doctors 
                WHERE Username = @u";

                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@u", req.Username);

                        using (var reader = cmd.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                return Unauthorized(new { message = "Sai tài khoản!" });
                            }

                            string storedHash = reader["PasswordHash"]?.ToString();

                            if (string.IsNullOrEmpty(storedHash))
                                return Unauthorized(new { message = "Tài khoản chưa có mật khẩu!" });

                            // băm mật khẩu nhập vào
                            string inputHash = HashPassword(req.Password);

                            // So sánh không phân biệt hoa/thường
                            if (!storedHash.Equals(inputHash, StringComparison.OrdinalIgnoreCase))
                            {
                                return Unauthorized(new { message = "Sai mật khẩu!" });
                            }

                            return Ok(new
                            {
                                message = "Đăng nhập thành công!",
                                doctorId = reader.GetInt32("DoctorID"),
                                fullName = reader.GetString("FullName")
                            });
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi server!", error = ex.Message });
            }
        }


        // =============================
        // Hàm băm mật khẩu SHA256
        // =============================
        private string HashPassword(string password)
        {
            using (var sha = SHA256.Create())
            {
                var bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                return BitConverter.ToString(bytes).Replace("-", "").ToLower();
            }
        }
    }
}