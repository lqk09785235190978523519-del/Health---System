using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using System.Collections.Generic;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProfilesController : ControllerBase
    {
        private readonly Database _db;

        public ProfilesController(Database db)
        {
            _db = db;
        }

        // =====================================================
        // 1️⃣ GET LIST PROFILES BY USER
        // =====================================================
        [HttpGet("{userId}")]
        public IActionResult GetProfiles(int userId)
        {
            var list = new List<object>();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
                SELECT 
                    ProfileID, 
                    LastName,
                    FirstName,
                    Gender,
                    Phone,
                    Age,
                    Email,
                    BirthDate,
                    Address,
                    LastUpdate,

                    HospitalID
                FROM patient_profiles
                WHERE UserID = @UserID";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userId);

                using var reader = cmd.ExecuteReader();
                while (reader.Read())
                {
                    // Full name
                    string fullName = $"{reader["LastName"]} {reader["FirstName"]}".Trim();

                    // Mask phone
                    string phone = reader["Phone"]?.ToString() ?? "";
                    string maskPhone = phone.Length >= 4
                        ? new string('*', phone.Length - 4) + phone.Substring(phone.Length - 4)
                        : phone;

                    list.Add(new
                    {
                        UserID = userId,                    // ⭐ THÊM DÒNG NÀY
                        ProfileID = reader["ProfileID"].ToString(),
                        FullName = fullName,
                        Gender = reader["Gender"]?.ToString(),
                        Phone = maskPhone,
                        Age = reader["Age"]?.ToString(),
                        BirthDate = reader["BirthDate"] == DBNull.Value
                        ? ""
                        : Convert.ToDateTime(reader["BirthDate"]).ToString("yyyy-MM-dd"),
                        Email = reader["Email"] == DBNull.Value ? "" : reader["Email"].ToString(),

                        Address = reader["Address"]?.ToString()
                    });
                }

                return Ok(list);
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"MySQL Error: {ex.Message}");
            }
        }

        // =====================================================
        // 2️⃣ CREATE NEW PROFILE
        // =====================================================
        [HttpPost]
        public IActionResult CreateProfile([FromBody] ProfileCreateRequest data)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // Lấy ProfileID mới dạng W25-XXXXXXX
                string getLastIdQuery = @"
                SELECT ProfileID 
                FROM patient_profiles 
                WHERE ProfileID LIKE 'W25-%'
                ORDER BY ProfileID DESC 
                LIMIT 1";

                string lastId = null;
                using (var lastCmd = new MySqlCommand(getLastIdQuery, conn))
                using (var reader = lastCmd.ExecuteReader())
                {
                    if (reader.Read())
                        lastId = reader.GetString("ProfileID");
                }

                string newProfileId = string.IsNullOrEmpty(lastId)
                    ? "W25-0000001"
                    : $"W25-{(int.Parse(lastId.Substring(4)) + 1):D7}";

                // Insert into DB
                string query = @"
                INSERT INTO patient_profiles 
                (ProfileID, UserID, HospitalID, LastName, FirstName, Age, Gender, Phone, Email, BirthDate, Address, LastUpdate)
                VALUES 
                (@ProfileID, @UserID, @HospitalID, @LastName, @FirstName, @Age, @Gender, @Phone, @Email, @BirthDate, @Address, NOW())";

                using var cmd = new MySqlCommand(query, conn);

                cmd.Parameters.AddWithValue("@ProfileID", newProfileId);
                cmd.Parameters.AddWithValue("@UserID", data.UserID);
                cmd.Parameters.AddWithValue("@HospitalID", (object?)data.HospitalID ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@LastName", data.LastName);
                cmd.Parameters.AddWithValue("@FirstName", data.FirstName);
                cmd.Parameters.AddWithValue("@Age", (object?)data.Age ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Gender", data.Gender);
                cmd.Parameters.AddWithValue("@Phone", data.Phone);
                cmd.Parameters.AddWithValue("@Email", (object?)data.Email ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@BirthDate", (object?)data.BirthDate ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Address", (object?)data.Address ?? DBNull.Value);

                cmd.ExecuteNonQuery();

                return Ok(new
                {
                    Message = "Profile created successfully",
                    ProfileID = newProfileId
                });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"MySQL Error: {ex.Message}");
            }
        }

        // ===============================================
        // 3️ UPDATE PROFILE
        // PUT: /api/Profiles/update
        // ===============================================
        [HttpPut("update")]
        public IActionResult UpdateProfile([FromBody] ProfileCreateRequest data)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"
        UPDATE patient_profiles SET
            LastName = @LastName,
            FirstName = @FirstName,
            Age = @Age,
            Gender = @Gender,
            Phone = @Phone,
            Email = @Email,
            BirthDate = @BirthDate,
            Address = @Address,
            LastUpdate = NOW()
        WHERE ProfileID = @ProfileID";

                using var cmd = new MySqlCommand(query, conn);

                cmd.Parameters.AddWithValue("@ProfileID", data.ProfileID);
                cmd.Parameters.AddWithValue("@LastName", data.LastName);
                cmd.Parameters.AddWithValue("@FirstName", data.FirstName);
                cmd.Parameters.AddWithValue("@Age", (object?)data.Age ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Gender", data.Gender);
                cmd.Parameters.AddWithValue("@Phone", data.Phone);
                cmd.Parameters.AddWithValue("@Email", (object?)data.Email ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@BirthDate", (object?)data.BirthDate ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Address", (object?)data.Address ?? DBNull.Value);

                int rows = cmd.ExecuteNonQuery();

                if (rows == 0)
                    return NotFound("ProfileID does not exist.");

                return Ok(new { Message = "Profile updated successfully" });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"MySQL Error: {ex.Message}");
            }
        }

        // ===============================================
        // 4️ DELETE PROFILE
        // DELETE: /api/Profiles/{profileId}
        // ===============================================
        [HttpDelete("{profileId}")]
        public IActionResult DeleteProfile(string profileId)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // ⚠️ Kiểm tra hồ sơ từng được sử dụng chưa
                string checkQuery = @"SELECT COUNT(*) FROM booking WHERE ProfileID = @ProfileID";

                using (var checkCmd = new MySqlCommand(checkQuery, conn))
                {
                    checkCmd.Parameters.AddWithValue("@ProfileID", profileId);
                    long count = (long)checkCmd.ExecuteScalar();

                    if (count > 0)
                    {
                        return BadRequest("This profile has booking and cannot be deleted.");
                    }
                }

                // 🔥 Tiến hành xóa
                string deleteQuery = @"DELETE FROM patient_profiles WHERE ProfileID = @ProfileID";

                using var cmd = new MySqlCommand(deleteQuery, conn);
                cmd.Parameters.AddWithValue("@ProfileID", profileId);

                int rows = cmd.ExecuteNonQuery();

                if (rows == 0)
                    return NotFound("ProfileID not found.");

                return Ok(new { Message = "Profile deleted successfully" });
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"MySQL Error: {ex.Message}");
            }
        }


    }
}
