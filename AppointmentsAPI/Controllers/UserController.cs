using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using AppointmentsAPI.Services;


namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UsersController : ControllerBase
    {
        private readonly Database _db;
        private readonly IConfiguration _config;
        private readonly EmailService _emailService;

        // Base URL cho Android Emulator
        private string GetBaseUrl() => "http://10.0.2.2:7143";


        public UsersController(Database db, IConfiguration config, EmailService emailService)
        {
            _db = db;
            _config = config;
            _emailService = emailService;
        }



        // ================================
        // GET: api/Users/list
        // ================================
        [HttpGet("list")]
        public IActionResult GetAllUsers()
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = "SELECT * FROM users ORDER BY CreatedAt DESC";

                    using (var cmd = new MySqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                    {
                        var list = new List<object>();

                        while (reader.Read())
                        {
                            list.Add(new
                            {
                                UserID = reader.GetInt32("UserID"),
                                FullName = reader["FullName"]?.ToString(),
                                Avatar = reader["Avatar"]?.ToString(),
                                Email = reader["Email"]?.ToString(),
                                Phone = reader["Phone"]?.ToString(),
                                Gender = reader["Gender"]?.ToString(),
                                BirthDate = reader["BirthDate"] != DBNull.Value
                                            ? (DateTime?)reader.GetDateTime("BirthDate")
                                            : null,
                                Role = reader["Role"]?.ToString(),
                                CreatedAt = reader["CreatedAt"]?.ToString()
                            });
                        }

                        return Ok(new
                        {
                            success = true,
                            total = list.Count,
                            data = list
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = "Lỗi server",
                    error = ex.Message
                });
            }
        }


        // ===========================
        // POST: api/Users/register
        // ===========================
        [HttpPost("register")]
        public IActionResult Register([FromBody] RegisterRequest request)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    // Kiểm tra email tồn tại
                    string checkQuery = "SELECT COUNT(*) FROM users WHERE Email = @Email";
                    using (var checkCmd = new MySqlCommand(checkQuery, conn))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", request.Email);
                        long count = (long)(checkCmd.ExecuteScalar() ?? 0);
                        if (count > 0)
                            return BadRequest(new { success = false, message = "Email đã tồn tại!" });
                    }

                    // Thêm user
                    string query = @"
                INSERT INTO users (FullName, Avatar, Email, PasswordHash, Phone, Gender)
                VALUES (@FullName, @Avatar, @Email, @PasswordHash, @Phone, @Gender)
            ";
                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@FullName", request.FullName);
                        cmd.Parameters.AddWithValue("@Avatar", request.Avatar ?? "default.png"); // 🆕 default avatar
                        cmd.Parameters.AddWithValue("@Email", request.Email);
                        cmd.Parameters.AddWithValue("@PasswordHash", request.Password);
                        cmd.Parameters.AddWithValue("@Phone", request.Phone ?? "");
                        cmd.Parameters.AddWithValue("@Gender", request.Gender ?? "Không xác định");

                        cmd.ExecuteNonQuery();
                    }
                }

                return Ok(new { success = true, message = "Đăng ký thành công!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi hệ thống", error = ex.Message });
            }
        }

        // ===========================
        // POST: api/Users/login
        // ===========================
        [HttpPost("login")]
        public IActionResult Login([FromBody] LoginRequest request)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    string query = "SELECT * FROM users WHERE Email = @Email AND PasswordHash = @PasswordHash";
                    using (var cmd = new MySqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Email", request.Email);
                        cmd.Parameters.AddWithValue("@PasswordHash", request.Password);

                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                var user = new
                                {
                                    UserID = reader.GetInt32("UserID"),
                                    FullName = reader["FullName"].ToString(),
                                    Avatar = reader["Avatar"]?.ToString(),     // 🆕 Avatar
                                    Email = reader["Email"].ToString(),
                                    Phone = reader["Phone"]?.ToString(),
                                    Gender = reader["Gender"]?.ToString(),
                                    BirthDate = reader["BirthDate"] != DBNull.Value ? (DateTime?)reader.GetDateTime("BirthDate") : null,
                                    Role = reader["Role"]?.ToString()
                                };

                                string token = GenerateJwtToken(user.Email, user.Role ?? "User");

                                return Ok(new
                                {
                                    success = true,
                                    message = "Đăng nhập thành công",
                                    token,
                                    data = user
                                });
                            }
                        }
                    }
                }

                return Unauthorized(new { success = false, message = "Email hoặc mật khẩu không đúng!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi hệ thống", error = ex.Message });
            }
        }

        // ===========================
        // JWT TOKEN GENERATOR
        // ===========================
        private string GenerateJwtToken(string email, string role)
        {
            var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]));
            var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, email),
                new Claim("role", role),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
            };

            var token = new JwtSecurityToken(
                issuer: _config["Jwt:Issuer"],
                audience: _config["Jwt:Audience"],
                claims: claims,
                expires: DateTime.Now.AddMinutes(Convert.ToDouble(_config["Jwt:ExpireMinutes"])),
                signingCredentials: credentials
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        // ===========================
        // PUT: api/Users/update/{userId}
        // ===========================
        [HttpPut("update/{userId}")]
        public IActionResult UpdateUser(int userId, [FromBody] UpdateUserRequest request)
        {
            try
            {
                using (var conn = _db.GetConnection())
                {
                    conn.Open();

                    // Check user tồn tại
                    string checkUser = "SELECT COUNT(*) FROM users WHERE UserID = @UserID";
                    using (var cmd = new MySqlCommand(checkUser, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userId);
                        long exists = (long)(cmd.ExecuteScalar() ?? 0);

                        if (exists == 0)
                            return NotFound(new { success = false, message = "User không tồn tại!" });
                    }

                    // Check email nếu đổi
                    if (!string.IsNullOrEmpty(request.Email))
                    {
                        string checkEmail = "SELECT COUNT(*) FROM users WHERE Email = @Email AND UserID != @UserID";
                        using (var cmd = new MySqlCommand(checkEmail, conn))
                        {
                            cmd.Parameters.AddWithValue("@Email", request.Email);
                            cmd.Parameters.AddWithValue("@UserID", userId);

                            long count = (long)(cmd.ExecuteScalar() ?? 0);
                            if (count > 0)
                                return BadRequest(new { success = false, message = "Email đã tồn tại!" });
                        }
                    }

                    // Update
                    string updateSql = @"
                UPDATE users SET
                    FullName = @FullName,
                    Avatar = @Avatar,
                    Email = @Email,
                    Phone = @Phone,
                    Gender = @Gender,
                    BirthDate = @BirthDate
                WHERE UserID = @UserID";

                    using (var cmd = new MySqlCommand(updateSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userId);
                        cmd.Parameters.AddWithValue("@FullName", request.FullName ?? "");
                        cmd.Parameters.AddWithValue("@Avatar", request.Avatar ?? "default.png");  // 🆕 Avatar
                        cmd.Parameters.AddWithValue("@Email", request.Email ?? "");
                        cmd.Parameters.AddWithValue("@Phone", request.Phone ?? "");
                        cmd.Parameters.AddWithValue("@Gender", request.Gender ?? "Không xác định");

                        if (request.BirthDate.HasValue)
                            cmd.Parameters.AddWithValue("@BirthDate", request.BirthDate.Value);
                        else
                            cmd.Parameters.AddWithValue("@BirthDate", DBNull.Value);

                        cmd.ExecuteNonQuery();
                    }

                    // Get lại user mới
                    string getSql = "SELECT * FROM users WHERE UserID = @UserID";
                    using (var cmd = new MySqlCommand(getSql, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", userId);

                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                var user = new
                                {
                                    UserID = reader.GetInt32("UserID"),
                                    FullName = reader["FullName"].ToString(),
                                    Avatar = reader["Avatar"]?.ToString(),  // 🆕 Avatar
                                    Email = reader["Email"].ToString(),
                                    Phone = reader["Phone"]?.ToString(),
                                    Gender = reader["Gender"]?.ToString(),
                                    BirthDate = reader["BirthDate"] != DBNull.Value ? (DateTime?)reader.GetDateTime("BirthDate") : null,
                                    Role = reader["Role"]?.ToString()
                                };

                                return Ok(new
                                {
                                    success = true,
                                    message = "Cập nhật thành công!",
                                    data = user
                                });
                            }
                        }
                    }
                }

                return BadRequest(new { success = false, message = "Không thể cập nhật user!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, message = "Lỗi server", error = ex.Message });
            }
        }

        [HttpPost("verify-password")]
        public IActionResult VerifyPassword([FromBody] VerifyPasswordRequest req)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string sql = "SELECT COUNT(*) FROM users WHERE UserID=@UserID AND PasswordHash=@Password";
                using var cmd = new MySqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID", req.UserId);
                cmd.Parameters.AddWithValue("@Password", req.CurrentPassword);

                long count = (long)(cmd.ExecuteScalar() ?? 0);

                if (count == 0)
                    return Ok(new { success = false, message = "Mật khẩu không đúng!" });

                return Ok(new { success = true, message = "Xác thực thành công!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, error = ex.Message });
            }
        }

        [HttpPost("send-otp")]
        public async Task<IActionResult> SendOtp([FromBody] SendOtpRequest req)
        {
            try
            {
                string otp = new Random().Next(100000, 999999).ToString();

                using var conn = _db.GetConnection();
                conn.Open();

                string insert = @"INSERT INTO password_otp (UserID, OTP, ExpireAt)
                          VALUES (@UserID, @OTP, @ExpireAt)";

                using var cmd = new MySqlCommand(insert, conn);
                cmd.Parameters.AddWithValue("@UserID", req.UserId);
                cmd.Parameters.AddWithValue("@OTP", otp);
                cmd.Parameters.AddWithValue("@ExpireAt", DateTime.Now.AddMinutes(5));
                cmd.ExecuteNonQuery();

                // Lấy email user
                string getEmailSql = "SELECT Email FROM users WHERE UserID = @UserID LIMIT 1";
                using var cmdEmail = new MySqlCommand(getEmailSql, conn);
                cmdEmail.Parameters.AddWithValue("@UserID", req.UserId);
                string? userEmail = cmdEmail.ExecuteScalar()?.ToString();

                if (string.IsNullOrEmpty(userEmail))
                    return BadRequest(new { success = false, message = "Không tìm thấy email user!" });

                // ⬅️ Gửi email OTP
                await _emailService.SendEmailAsync(
                    userEmail,
                    "Mã OTP xác thực đổi mật khẩu",
                    $"<h2>Mã OTP của bạn: <b>{otp}</b></h2><p>OTP này có hiệu lực trong 5 phút.</p>"
                );

                return Ok(new { success = true, message = "OTP đã gửi qua email!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, error = ex.Message });
            }
        }

        [HttpPost("verify-otp")]
        public IActionResult VerifyOtp([FromBody] VerifyOtpRequest req)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string sql = @"SELECT Id FROM password_otp 
                       WHERE UserID=@UserID AND OTP=@OTP AND IsUsed=0 AND ExpireAt > NOW()
                       ORDER BY Id DESC LIMIT 1";

                using var cmd = new MySqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@UserID", req.UserId);
                cmd.Parameters.AddWithValue("@OTP", req.OTP);

                var result = cmd.ExecuteScalar();
                if (result == null)
                    return Ok(new { success = false, message = "OTP không hợp lệ!" });

                int otpId = Convert.ToInt32(result);

                string update = "UPDATE password_otp SET IsUsed = 1 WHERE Id = @Id";
                using var cmd2 = new MySqlCommand(update, conn);
                cmd2.Parameters.AddWithValue("@Id", otpId);
                cmd2.ExecuteNonQuery();

                return Ok(new { success = true, message = "OTP hợp lệ!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, error = ex.Message });
            }
        }

        [HttpPut("change-password")]
        public IActionResult ChangePassword([FromBody] ChangePasswordRequest req)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string update = "UPDATE users SET PasswordHash=@NewPassword WHERE UserID=@UserID";

                using var cmd = new MySqlCommand(update, conn);
                cmd.Parameters.AddWithValue("@UserID", req.UserId);
                cmd.Parameters.AddWithValue("@NewPassword", req.NewPassword);
                cmd.ExecuteNonQuery();

                return Ok(new { success = true, message = "Đổi mật khẩu thành công!" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, error = ex.Message });
            }
        }

        // =============================================
        //  POST: api/Users/upload-avatar/{userId}
        // =============================================
        [HttpPost("upload-avatar/{userId}")]
        public async Task<IActionResult> UploadAvatar(int userId, IFormFile file)
        {
            if (file == null || file.Length == 0)
                return BadRequest(new { success = false, message = "File không hợp lệ!" });

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // Check user
                string checkSql = "SELECT COUNT(*) FROM users WHERE UserID = @UserID";
                using (var cmd = new MySqlCommand(checkSql, conn))
                {
                    cmd.Parameters.AddWithValue("@UserID", userId);
                    long exists = (long)(cmd.ExecuteScalar() ?? 0);
                    if (exists == 0)
                        return NotFound(new { success = false, message = "User không tồn tại!" });
                }

                // Tạo folder upload
                string folderPath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads", "avatars");
                if (!Directory.Exists(folderPath))
                    Directory.CreateDirectory(folderPath);

                // Tạo tên file
                string ext = Path.GetExtension(file.FileName);
                string fileName = $"avatar_{userId}_{Guid.NewGuid()}{ext}";
                string fullPath = Path.Combine(folderPath, fileName);

                // Lưu file
                using (var stream = new FileStream(fullPath, FileMode.Create))
                {
                    await file.CopyToAsync(stream);
                }

                // Cập nhật DB
                string updateSql = "UPDATE users SET Avatar=@Avatar WHERE UserID=@UserID";
                using (var cmd = new MySqlCommand(updateSql, conn))
                {
                    cmd.Parameters.AddWithValue("@UserID", userId);
                    cmd.Parameters.AddWithValue("@Avatar", fileName);
                    cmd.ExecuteNonQuery();
                }

                // Base URL đúng cho Android Emulator
                string baseUrl = GetBaseUrl();
                string avatarUrl = $"{baseUrl}/uploads/avatars/{fileName}";

                return Ok(new
                {
                    success = true,
                    message = "Upload avatar thành công!",
                    avatar = avatarUrl
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { success = false, error = ex.Message });
            }
        }

    }
}
