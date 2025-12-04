using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using System.Data;

namespace AppointmentsAPI.Controllers
{
    [Route("api/weight")]
    [ApiController]
    public class WeightRecordController : ControllerBase
    {
        private readonly Database _db;

        public WeightRecordController(Database db)
        {
            _db = db;
        }

        // ============================================
        // 1) LẤY DANH SÁCH CÂN NẶNG THEO PROFILE
        // ============================================
        [HttpGet("list/{profileId}")]
        public IActionResult GetList(string profileId)
        {
            var list = new List<WeightRecord>();

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"SELECT * FROM WeightRecords
                           WHERE ProfileId = @ProfileId
                           ORDER BY MeasuredAt DESC";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileId", profileId);

            using var rd = cmd.ExecuteReader();
            while (rd.Read())
            {
                list.Add(new WeightRecord
                {
                    Id = rd.GetInt32("Id"),
                    ProfileId = rd.GetString("ProfileId"),
                    Weight = rd.GetDouble("Weight"),
                    Height = rd.GetDouble("Height"),
                    BMI = rd.GetDouble("BMI"),
                    Category = rd.GetString("Category"),
                    Note = rd["Note"]?.ToString(),
                    MeasuredAt = rd.GetDateTime("MeasuredAt"),
                    CreatedAt = rd.GetDateTime("CreatedAt")
                });
            }

            return Ok(list);
        }

        // ============================================
        // 2) LẤY THỐNG KÊ MIN/MAX CÂN – CHIỀU CAO – BMI
        // ============================================
        [HttpGet("stats/{profileId}")]
        public IActionResult GetStats(string profileId)
        {
            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
                SELECT
                    MIN(Weight) AS WeightMin,
                    MAX(Weight) AS WeightMax,
                    MIN(Height) AS HeightMin,
                    MAX(Height) AS HeightMax,
                    MIN(BMI) AS BMIMin,
                    MAX(BMI) AS BMIMax
                FROM WeightRecords
                WHERE ProfileId = @ProfileId";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileId", profileId);

            using var rd = cmd.ExecuteReader();
            rd.Read();

            return Ok(new
            {
                weightMin = rd.IsDBNull("WeightMin") ? (double?)null : rd.GetDouble("WeightMin"),
                weightMax = rd.IsDBNull("WeightMax") ? (double?)null : rd.GetDouble("WeightMax"),

                heightMin = rd.IsDBNull("HeightMin") ? (double?)null : rd.GetDouble("HeightMin"),
                heightMax = rd.IsDBNull("HeightMax") ? (double?)null : rd.GetDouble("HeightMax"),

                bmiMin = rd.IsDBNull("BMIMin") ? (double?)null : rd.GetDouble("BMIMin"),
                bmiMax = rd.IsDBNull("BMIMax") ? (double?)null : rd.GetDouble("BMIMax")
            });
        }

        // ============================================
        // 3) THÊM LẦN ĐO CÂN NẶNG
        // ============================================
        [HttpPost("add")]
        public IActionResult Add([FromBody] WeightRecord wr)
        {
            if (wr.MeasuredAt == DateTime.MinValue)
            {
                return BadRequest(new { success = false, message = "Thời gian đo không hợp lệ!" });
            }

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
                INSERT INTO WeightRecords
                (ProfileID, Weight, Height, BMI, Category, Note, MeasuredAt)
                VALUES (@ProfileID, @Weight, @Height, @BMI, @Category, @Note, @MeasuredAt)";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@ProfileID", wr.ProfileId);
            cmd.Parameters.AddWithValue("@Weight", wr.Weight);
            cmd.Parameters.AddWithValue("@Height", wr.Height);
            cmd.Parameters.AddWithValue("@BMI", wr.BMI);
            cmd.Parameters.AddWithValue("@Category", wr.Category);
            cmd.Parameters.AddWithValue("@Note", wr.Note ?? "");
            cmd.Parameters.AddWithValue("@MeasuredAt", wr.MeasuredAt);

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }

        // ============================================
        // 4) UPDATE LẦN ĐO CÂN NẶNG
        // ============================================
        [HttpPut("update/{id}")]
        public IActionResult Update(int id, [FromBody] WeightRecord wr)
        {
            if (wr.MeasuredAt == DateTime.MinValue)
            {
                return BadRequest(new { success = false, message = "Thời gian đo không hợp lệ!" });
            }

            using var con = _db.GetConnection();
            con.Open();

            string sql = @"
                UPDATE WeightRecords
                SET 
                    Weight = @Weight,
                    Height = @Height,
                    BMI = @BMI,
                    Category = @Category,
                    Note = @Note,
                    MeasuredAt = @MeasuredAt
                WHERE Id = @Id";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@Id", id);
            cmd.Parameters.AddWithValue("@Weight", wr.Weight);
            cmd.Parameters.AddWithValue("@Height", wr.Height);
            cmd.Parameters.AddWithValue("@BMI", wr.BMI);
            cmd.Parameters.AddWithValue("@Category", wr.Category);
            cmd.Parameters.AddWithValue("@Note", wr.Note ?? "");
            cmd.Parameters.AddWithValue("@MeasuredAt", wr.MeasuredAt);

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }

        // ============================================
        // 5) XÓA LẦN ĐO
        // ============================================
        [HttpDelete("delete/{id}")]
        public IActionResult Delete(int id)
        {
            using var con = _db.GetConnection();
            con.Open();

            string sql = @"DELETE FROM WeightRecords WHERE Id = @Id";

            using var cmd = new MySqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@Id", id);

            cmd.ExecuteNonQuery();

            return Ok(new { success = true });
        }
    }
}
