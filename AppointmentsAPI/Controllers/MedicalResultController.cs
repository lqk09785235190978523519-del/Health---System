using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using AppointmentsAPI.Mode;
using System;
using System.IO;
using System.Threading.Tasks;
using System.Collections.Generic;
using System.Data;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MedicalResultController : ControllerBase
    {
        private readonly Database _db;
        private readonly IWebHostEnvironment _env;

        public MedicalResultController(Database db, IWebHostEnvironment env)
        {
            _db = db;
            _env = env;
        }

        // ============================
        // ✅ API: Upload kết quả khám
        // ============================
        [HttpPost("UploadResult")]
        public async Task<IActionResult> UploadResult([FromForm] Result dto)
        {
            if (dto.AppointmentID <= 0)
                return BadRequest(new { message = "AppointmentID is required" });

            if (dto.ResultImage == null)
                return BadRequest(new { message = "ResultImage is required" });

            try
            {
                // Folder upload
                string webRootPath = _env.WebRootPath ?? Path.Combine(Directory.GetCurrentDirectory(), "wwwroot");
                string folderPath = Path.Combine(webRootPath, "result-images");

                if (!Directory.Exists(folderPath))
                    Directory.CreateDirectory(folderPath);

                string fileName = $"{Guid.NewGuid()}{Path.GetExtension(dto.ResultImage.FileName)}";
                string filePath = Path.Combine(folderPath, fileName);

                using (var stream = new FileStream(filePath, FileMode.Create))
                {
                    await dto.ResultImage.CopyToAsync(stream);
                }

                using (var conn = _db.GetConnection())
                {
                    await conn.OpenAsync();

                    // =====================================
                    //  INSERT kết quả vào bảng Results
                    //  Kèm ResultDelivered = 1 (TRUE)
                    // =====================================
                    string insertQuery = @"INSERT INTO Results 
                        (AppointmentID, Diagnosis, ResultText, ResultImage, CreatedAt)
                        VALUES 
                        (@AppointmentID, @Diagnosis, @ResultText, @ResultImage, NOW())";

                    using (var cmd = new MySqlCommand(insertQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("@AppointmentID", dto.AppointmentID);
                        cmd.Parameters.AddWithValue("@Diagnosis", dto.Diagnosis);
                        cmd.Parameters.AddWithValue("@ResultText", dto.ResultText);
                        cmd.Parameters.AddWithValue("@ResultImage", fileName);
                        await cmd.ExecuteNonQueryAsync();
                    }
                }

                return Ok(new
                {
                    message = "Đã trả kết quả cho bệnh nhân",
                    AppointmentID = dto.AppointmentID,
                    Image = $"/result-images/{fileName}"
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi khi upload kết quả", error = ex.Message });
            }
        }

        // ===============================
        //  API: Lấy danh sách kết quả
        // ===============================
        [HttpGet]
        public async Task<IActionResult> GetAllResults()
        {
            try
            {
                var results = new List<ResultViewModel>();

                using (var conn = _db.GetConnection())
                {
                    await conn.OpenAsync();
                    string query = "SELECT * FROM Results";

                    using (var cmd = new MySqlCommand(query, conn))
                    using (var reader = await cmd.ExecuteReaderAsync())
                    {
                        while (await reader.ReadAsync())
                        {
                            results.Add(new ResultViewModel
                            {
                                ResultID = reader.GetInt32("ResultID"),
                                AppointmentID = reader.GetInt32("AppointmentID"),
                                Diagnosis = reader["Diagnosis"]?.ToString(),
                                ResultText = reader["ResultText"]?.ToString(),
                                ResultImage = reader["ResultImage"]?.ToString(),
                                CreatedAt = reader.GetDateTime("CreatedAt"),
                            });
                        }
                    }
                }

                return Ok(results);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi khi lấy danh sách kết quả", error = ex.Message });
            }
        }
    }
}