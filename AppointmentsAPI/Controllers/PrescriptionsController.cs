using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System;
using System.Collections.Generic;
using AppointmentsAPI.Mode;

[Route("api/[controller]")]
[ApiController]
public class PrescriptionsController : ControllerBase
{
    private readonly Database _db;

    public PrescriptionsController(Database db)
    {
        _db = db;
    }

    // POST: api/prescriptions/create
    [HttpPost("create")]
    public IActionResult CreatePrescription([FromBody] PrescriptionCreateDto dto)
    {
        if (dto == null || dto.Medicines == null || dto.Medicines.Count == 0)
            return BadRequest(new { message = "Đơn thuốc không có thuốc nào!" });

        try
        {
            int prescriptionId = 0;

            using (var conn = _db.GetConnection())
            {
                conn.Open();

                string sqlCreatePrescription = @"
                        INSERT INTO prescriptions (AppointmentID)
                       VALUES (@AppointmentID);
                        SELECT LAST_INSERT_ID();
                      ";

                using (var cmd = new MySqlCommand(sqlCreatePrescription, conn))
                {
                    cmd.Parameters.AddWithValue("@AppointmentID", dto.AppointmentID);
                    prescriptionId = Convert.ToInt32(cmd.ExecuteScalar());
                }


                string sqlAddItem = @"
                            INSERT INTO prescription_items 
                             (PrescriptionID, MedicineID, Quantity, UsageTime)
                              VALUES (@PrescriptionID, @MedicineID, @Quantity, @UsageTime);
                                 ";


                foreach (var item in dto.Medicines)
                {
                    using (var cmd = new MySqlCommand(sqlAddItem, conn))
                    {
                        cmd.Parameters.AddWithValue("@PrescriptionID", prescriptionId);
                        cmd.Parameters.AddWithValue("@MedicineID", item.MedicineID);
                        cmd.Parameters.AddWithValue("@Quantity", item.Quantity);
                        cmd.Parameters.AddWithValue("@UsageTime", item.UsageTime ?? "");
                        cmd.ExecuteNonQuery();
                    }
                }
            }

            return Ok(new { message = "Tạo đơn thuốc thành công!", PrescriptionID = prescriptionId });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = "Lỗi khi tạo đơn thuốc", error = ex.Message });
        }
    }
}