using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using System.Data;

namespace AppointmentsAPI.Controllers
{
    [Route("api/bp")]
    [ApiController]
    public class BloodPressureController : ControllerBase
    {
        private readonly Database _db;

        public BloodPressureController(Database db)
        {
            _db = db;
        }

        // =====================================================
        // 1) LẤY DANH SÁCH LẦN ĐO THEO PROFILE (NEWEST FIRST)
        // =====================================================
        [HttpGet("list/{profileId}")]
        public IActionResult GetList(string profileId)
        {
            var list = new List<BloodPressureRecord>();

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"SELECT * FROM BloodPressureRecords 
                           WHERE ProfileId = @ProfileId
                           ORDER BY MeasuredAt DESC";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileId", profileId);

            using var rd = cmd.ExecuteReader();
            while (rd.Read())
            {
                list.Add(new BloodPressureRecord
                {
                    Id = rd.GetInt32("Id"),
                    ProfileId = rd.GetString("ProfileId"),
                    Systolic = rd.GetInt32("Systolic"),
                    Diastolic = rd.GetInt32("Diastolic"),
                    Pulse = rd.GetInt32("Pulse"),
                    MeasuredAt = rd.GetDateTime("MeasuredAt"),
                    Note = rd["Note"]?.ToString(),
                    CreatedAt = rd.GetDateTime("CreatedAt")
                });
            }

            return Ok(list);
        }

        // =====================================================
        // 2) LẤY THỐNG KÊ MIN/MAX – FIXED (TRÁNH NULL CRASH)
        // =====================================================
        [HttpGet("stats/{profileId}")]
        public IActionResult GetStats(string profileId)
        {
            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
        SELECT 
            MIN(Systolic) AS SystolicMin,
            MAX(Systolic) AS SystolicMax,
            MIN(Diastolic) AS DiastolicMin,
            MAX(Diastolic) AS DiastolicMax,
            MIN(Pulse) AS PulseMin,
            MAX(Pulse) AS PulseMax
        FROM BloodPressureRecords
        WHERE ProfileId = @ProfileId";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileId", profileId);

            using var rd = cmd.ExecuteReader();
            if (!rd.Read())
                return Ok(new { });

            return Ok(new
            {
                systolicMin = rd.IsDBNull("SystolicMin") ? (int?)null : rd.GetInt32("SystolicMin"),
                systolicMax = rd.IsDBNull("SystolicMax") ? (int?)null : rd.GetInt32("SystolicMax"),

                diastolicMin = rd.IsDBNull("DiastolicMin") ? (int?)null : rd.GetInt32("DiastolicMin"),
                diastolicMax = rd.IsDBNull("DiastolicMax") ? (int?)null : rd.GetInt32("DiastolicMax"),

                pulseMin = rd.IsDBNull("PulseMin") ? (int?)null : rd.GetInt32("PulseMin"),
                pulseMax = rd.IsDBNull("PulseMax") ? (int?)null : rd.GetInt32("PulseMax")
            });
        }

        // =====================================================
        // 3) THÊM LẦN ĐO – VALIDATE NGÀY GIỜ
        // =====================================================
        [HttpPost("add")]
        public IActionResult Add([FromBody] BloodPressureRecord bp)
        {
            if (bp.MeasuredAt == DateTime.MinValue)
            {
                return BadRequest(new { success = false, message = "Thời gian đo không hợp lệ!" });
            }

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
                INSERT INTO BloodPressureRecords
                (ProfileId, Systolic, Diastolic, Pulse, MeasuredAt, Note)
                VALUES (@ProfileId, @Systolic, @Diastolic, @Pulse, @MeasuredAt, @Note)";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileId", bp.ProfileId);
            cmd.Parameters.AddWithValue("@Systolic", bp.Systolic);
            cmd.Parameters.AddWithValue("@Diastolic", bp.Diastolic);
            cmd.Parameters.AddWithValue("@Pulse", bp.Pulse);
            cmd.Parameters.AddWithValue("@MeasuredAt", bp.MeasuredAt);
            cmd.Parameters.AddWithValue("@Note", bp.Note ?? "");

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }

        // =====================================================
        // 4) UPDATE LẦN ĐO – SAFE VALIDATION
        // =====================================================
        [HttpPut("update/{id}")]
        public IActionResult Update(int id, [FromBody] BloodPressureRecord bp)
        {
            if (bp.MeasuredAt == DateTime.MinValue)
            {
                return BadRequest(new { success = false, message = "Thời gian đo không hợp lệ!" });
            }

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
                UPDATE BloodPressureRecords
                SET 
                    Systolic = @Systolic,
                    Diastolic = @Diastolic,
                    Pulse = @Pulse,
                    MeasuredAt = @MeasuredAt,
                    Note = @Note
                WHERE Id = @Id";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@Id", id);
            cmd.Parameters.AddWithValue("@Systolic", bp.Systolic);
            cmd.Parameters.AddWithValue("@Diastolic", bp.Diastolic);
            cmd.Parameters.AddWithValue("@Pulse", bp.Pulse);
            cmd.Parameters.AddWithValue("@MeasuredAt", bp.MeasuredAt);
            cmd.Parameters.AddWithValue("@Note", bp.Note ?? "");

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }

        // =====================================================
        // 5) XÓA LẦN ĐO
        // =====================================================
        [HttpDelete("delete/{id}")]
        public IActionResult Delete(int id)
        {
            using var con = _db.GetConnection();
            con.Open();

            string sql = @"DELETE FROM BloodPressureRecords WHERE Id = @Id";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@Id", id);

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }
    }
}
