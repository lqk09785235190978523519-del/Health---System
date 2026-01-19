using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System.Collections.Generic;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DoctorsController : ControllerBase
    {
        private readonly Database _db;

        public DoctorsController(Database db)
        {
            _db = db;
        }
        [HttpGet("{id}")]
        public IActionResult GetDoctorById(int id)
        {
            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"SELECT DoctorID, FullName, Specialty, Room, Phone, Email 
                                 FROM doctors
                                 WHERE DoctorID = @id";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@id", id);

                using var reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    var doc = new
                    {
                        DoctorID = reader.GetInt32("DoctorID"),
                        FullName = reader["FullName"].ToString(),
                        Specialty = reader["Specialty"].ToString(),
                        Room = reader["Room"].ToString(),
                        Phone = reader["Phone"].ToString(),
                        Email = reader["Email"].ToString()
                    };

                    return Ok(doc);
                }

                return NotFound("Doctor not found");
            }
            catch (Exception ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        [HttpGet]
        public IActionResult GetDoctors([FromQuery] int? departmentId = null)
        {
            var list = new List<object>();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"SELECT DoctorID, FullName, Specialty, Room, Phone, Email 
                                 FROM doctors
                                 WHERE (@depId IS NULL OR DepartmentID = @depId)
                                 ORDER BY FullName";

                using var cmd = new MySqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@depId", departmentId);

                using var reader = cmd.ExecuteReader();
                while (reader.Read())
                {
                    list.Add(new
                    {
                        DoctorID = reader.GetInt32("DoctorID"),
                        FullName = reader["FullName"].ToString(),
                        Specialty = reader["Specialty"].ToString(),
                        Room = reader["Room"].ToString(),
                        Phone = reader["Phone"].ToString(),
                        Email = reader["Email"].ToString()
                    });
                }
                return Ok(list);
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, ex.Message);
            }
        }
    }
}