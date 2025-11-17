using Microsoft.AspNetCore.Mvc;
using MySql.Data.MySqlClient;
using AppointmentsAPI.Data;
using System;
using System.Collections.Generic;

namespace AppointmentsAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SchedulesController : ControllerBase
    {
        private readonly Database _db;

        public SchedulesController(Database db)
        {
            _db = db;
        }

        // GET /api/Schedules/department/{departmentId}/date/{date}
        // trả về: { availableDates: [ "yyyy-MM-dd", ... ], schedules: [ { schedule... , timeSlots: [...] }, ... ] }
        [HttpGet("department/{departmentId}/date/{date}")]
        public IActionResult GetDoctorSchedulesWithTimeSlots(int departmentId, string date)
        {
            var resultObject = new Dictionary<string, object>();
            var schedulesResult = new List<object>();
            var availableDates = new List<string>();

            try
            {
                using var conn = _db.GetConnection();
                conn.Open();

                // 1) Lấy danh sách ngày khả dụng (distinct WorkDate) — giới hạn từ hôm nay trở đi
                string qDates = @"
                    SELECT DISTINCT WorkDate
                    FROM doctor_schedules
                    WHERE DepartmentID = @DepartmentID
                      AND WorkDate >= CURDATE()
                      AND Status = 'available'
                    ORDER BY WorkDate";

                using (var cmdDates = new MySqlCommand(qDates, conn))
                {
                    cmdDates.Parameters.AddWithValue("@DepartmentID", departmentId);
                    using var rDates = cmdDates.ExecuteReader();
                    while (rDates.Read())
                    {
                        // chuẩn hoá về yyyy-MM-dd
                        var wd = Convert.ToDateTime(rDates["WorkDate"]);
                        availableDates.Add(wd.ToString("yyyy-MM-dd"));
                    }

                    rDates.Close();
                }

                // 2) Lấy danh sách schedule + bác sĩ cho ngày được chọn (date param)
                string qSchedules = @"
                    SELECT s.ScheduleID, s.DoctorID, s.DepartmentID, s.WorkDate,
                           s.StartTime, s.EndTime, s.MaxPatients, s.CurrentPatients, s.Status as ScheduleStatus,
                           d.FullName, d.Room, d.Specialty
                    FROM doctor_schedules s
                    INNER JOIN doctors d ON d.DoctorID = s.DoctorID
                    WHERE s.DepartmentID = @DepartmentID
                      AND s.WorkDate = @WorkDate
                      AND s.Status = 'available'
                    ORDER BY s.StartTime, d.FullName";

                var scheduleList = new List<Dictionary<string, object>>();

                using (var cmd = new MySqlCommand(qSchedules, conn))
                {
                    cmd.Parameters.AddWithValue("@DepartmentID", departmentId);
                    cmd.Parameters.AddWithValue("@WorkDate", date);

                    using var reader = cmd.ExecuteReader();
                    while (reader.Read())
                    {
                        var item = new Dictionary<string, object>
                        {
                            ["scheduleId"] = reader["ScheduleID"],
                            ["doctorId"] = reader["DoctorID"],
                            ["departmentId"] = reader["DepartmentID"],
                            ["workDate"] = Convert.ToDateTime(reader["WorkDate"]).ToString("yyyy-MM-dd"),
                            ["startTime"] = FormatTime(reader["StartTime"]),
                            ["endTime"] = FormatTime(reader["EndTime"]),
                            ["maxPatients"] = reader["MaxPatients"],
                            ["currentPatients"] = reader["CurrentPatients"],
                            ["scheduleStatus"] = reader["ScheduleStatus"]?.ToString(),
                            ["fullName"] = reader["FullName"]?.ToString(),
                            ["room"] = reader["Room"]?.ToString(),
                            ["specialty"] = reader["Specialty"]?.ToString()
                        };

                        scheduleList.Add(item);
                    }

                    reader.Close();
                }

                // 3) Lấy time slots cho các schedule đã lấy (1 query/ schedule)
                foreach (var sch in scheduleList)
                {
                    string qSlots = @"
                        SELECT TimeSlotID, StartTime, EndTime, MaxPatients, CurrentPatients, Status
                        FROM doctor_time_slots
                        WHERE ScheduleID = @ScheduleID
                        ORDER BY StartTime";

                    using var cmdSlot = new MySqlCommand(qSlots, conn);
                    cmdSlot.Parameters.AddWithValue("@ScheduleID", sch["scheduleId"]);

                    var slots = new List<Dictionary<string, object>>();
                    using var slotReader = cmdSlot.ExecuteReader();
                    while (slotReader.Read())
                    {
                        slots.Add(new Dictionary<string, object>
                        {
                            ["timeSlotId"] = slotReader["TimeSlotID"],
                            ["startTime"] = FormatTime(slotReader["StartTime"]),
                            ["endTime"] = FormatTime(slotReader["EndTime"]),
                            ["maxPatients"] = slotReader["MaxPatients"],
                            ["currentPatients"] = slotReader["CurrentPatients"],
                            ["status"] = slotReader["Status"]?.ToString()
                        });
                    }
                    slotReader.Close();

                    // thêm timeSlots vào schedule object trả về
                    schedulesResult.Add(new
                    {
                        scheduleId = sch["scheduleId"],
                        doctorId = sch["doctorId"],
                        departmentId = sch["departmentId"],
                        workDate = sch["workDate"],
                        startTime = sch["startTime"],
                        endTime = sch["endTime"],
                        maxPatients = sch["maxPatients"],
                        currentPatients = sch["currentPatients"],
                        scheduleStatus = sch["scheduleStatus"],
                        fullName = sch["fullName"],
                        room = sch["room"],
                        specialty = sch["specialty"],
                        timeSlots = slots
                    });
                }

                // 4) Build response object
                resultObject["availableDates"] = availableDates;   // list of "yyyy-MM-dd"
                resultObject["schedules"] = schedulesResult;

                return Ok(resultObject);
            }
            catch (MySqlException ex)
            {
                return StatusCode(500, ex.Message);
            }
        }

        // helper format time
        private static string FormatTime(object timeValue)
        {
            if (timeValue == null) return "";
            if (timeValue is TimeSpan ts) return ts.ToString(@"hh\:mm");
            if (DateTime.TryParse(timeValue.ToString(), out var dt)) return dt.ToString("HH:mm");
            var s = timeValue.ToString();
            if (s.Length >= 5) return s.Substring(0, 5);
            return s;
        }
    }
}
