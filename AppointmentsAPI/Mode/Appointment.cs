namespace AppointmentsAPI.Mode
{
    public class Appointment
    {
        public int AppointmentID { get; set; }     // Mã lịch khám
        public int UserID { get; set; }
        public string UserName { get; set; }// Mã người dùng (bệnh nhân)
        public int ScheduleID { get; set; }        // Mã ca khám (liên kết với doctor_schedule)
        public DateTime AppointmentDate { get; set; } // Ngày giờ đặt khám
        public string Status { get; set; }         // Trạng thái lịch khám
        public string Note { get; set; }
        public DateTime? ResultDate { get; set; }

        public bool HasResult { get; set; }
    }
}
