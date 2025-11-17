using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System.Collections.Generic;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DepartmentsController : ControllerBase
    {
        private readonly Database _db;

        public DepartmentsController(Database db)
        {
            _db = db;
        }

        [HttpGet]
        public IActionResult GetDepartments()
        {
            var list = new List<object>();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                string query = @"SELECT DepartmentID, DepartmentName, Description, Price 
                                 FROM departments 
                                 ORDER BY DepartmentName";

                using var cmd = new MySqlCommand(query, conn);
                using var reader = cmd.ExecuteReader();
                while (reader.Read())
                {
                    list.Add(new
                    {
                        DepartmentID = reader.GetInt32("DepartmentID"),
                        DepartmentName = reader["DepartmentName"].ToString(),
                        Description = reader["Description"].ToString(),
                        Price = reader.GetInt32("Price")
                    });
                }

                return Ok(list);
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, $"MySQL Error: {ex.Message}");
            }
        }
    }
}
