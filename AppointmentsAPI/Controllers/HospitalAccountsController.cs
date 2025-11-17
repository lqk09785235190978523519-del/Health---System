using AppointmentsAPI.Mode;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class HospitalAccountsController : ControllerBase
    {
        private readonly Database _db;

        public HospitalAccountsController(Database db)
        {
            _db = db;
        }

        // =======================================================
        // ✅ API 1: Đăng nhập (login)
        // =======================================================
        [HttpPost("login")]
        public IActionResult Login([FromBody] HospitalAccount loginRequest)
        {
            if (string.IsNullOrEmpty(loginRequest.Email) || string.IsNullOrEmpty(loginRequest.PasswordHash))
                return BadRequest(new { success = false, message = "Thiếu thông tin đăng nhập" });

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = "SELECT * FROM hospital_accounts WHERE Email = @Email AND PasswordHash = @PasswordHash";
                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Email", loginRequest.Email);
                cmd.Parameters.AddWithValue("@PasswordHash", loginRequest.PasswordHash);

                using var reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    var account = new HospitalAccount
                    {
                        AccountID = reader.GetInt32("AccountID"),
                        HospitalID = reader.GetInt32("HospitalID"),
                        Email = reader.GetString("Email"),
                        PasswordHash = reader.GetString("PasswordHash"),
                        CreatedAt = reader.GetDateTime("CreatedAt")
                    };

                    return Ok(new
                    {
                        success = true,
                        message = "Đăng nhập thành công",
                        data = account
                    });
                }

                return Unauthorized(new { success = false, message = "Sai email hoặc mật khẩu" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi hệ thống", error = ex.Message });
            }
        }

        // =======================================================
        // ✅ API 2: Đăng ký (register)
        // =======================================================
        [HttpPost("register")]
        public IActionResult Register([FromBody] HospitalAccount registerRequest)
        {
            if (string.IsNullOrEmpty(registerRequest.Email) || string.IsNullOrEmpty(registerRequest.PasswordHash))
                return BadRequest(new { success = false, message = "Thiếu email hoặc mật khẩu" });

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // Kiểm tra email trùng
                string checkQuery = "SELECT COUNT(*) FROM hospital_accounts WHERE Email = @Email";
                using (var checkCmd = new MySqlCommand(checkQuery, conn))
                {
                    checkCmd.Parameters.AddWithValue("@Email", registerRequest.Email);
                    int exists = Convert.ToInt32(checkCmd.ExecuteScalar());
                    if (exists > 0)
                        return Conflict(new { success = false, message = "Email đã được sử dụng" });
                }

                // Chèn tài khoản mới
                string insertQuery = @"
                    INSERT INTO hospital_accounts (HospitalID, Email, PasswordHash, CreatedAt)
                    VALUES (@HospitalID, @Email, @PasswordHash, NOW());
                    SELECT LAST_INSERT_ID();";

                using (var cmd = new MySqlCommand(insertQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@HospitalID", registerRequest.HospitalID);
                    cmd.Parameters.AddWithValue("@Email", registerRequest.Email);
                    cmd.Parameters.AddWithValue("@PasswordHash", registerRequest.PasswordHash);

                    int newId = Convert.ToInt32(cmd.ExecuteScalar());

                    var newAccount = new
                    {
                        AccountID = newId,
                        registerRequest.Email,
                        registerRequest.HospitalID,
                        registerRequest.CreatedAt
                    };

                    return Ok(new
                    {
                        success = true,
                        message = "Đăng ký thành công",
                        data = newAccount
                    });
                }
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi cơ sở dữ liệu", error = ex.Message });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi hệ thống", error = ex.Message });
            }
        }
    }
}
