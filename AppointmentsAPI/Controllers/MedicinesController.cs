using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System.Collections.Generic;
namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MedicinesController : ControllerBase
    {
        private readonly Database _db;

        public MedicinesController(Database db)
        {
            _db = db;
        }

        // GET: api/medicines
        [HttpGet]
        public IActionResult GetMedicines()
        {
            var list = new List<object>();

            using (var conn = _db.GetConnection())
            {
                conn.Open();

                string sql = "SELECT MedicineID, MedicineName FROM medicines";

                using (var cmd = new MySqlCommand(sql, conn))
                {
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            list.Add(new
                            {
                                MedicineID = reader.GetInt32("MedicineID"),
                                MedicineName = reader.GetString("MedicineName")
                            });
                        }
                    }
                }
            }

            return Ok(list);
        }
    }
}