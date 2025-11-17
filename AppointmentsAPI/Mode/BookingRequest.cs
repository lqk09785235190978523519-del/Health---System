namespace AppointmentsAPI.Mode
{
    public class BookingRequest
    {
        public int UserID { get; set; }          // ID tài khoản
        public string ProfileID { get; set; }    // Mã hồ sơ bệnh nhân
        public int ScheduleID { get; set; }      // Lịch làm việc bác sĩ
        public int TimeSlotID { get; set; }      // Khung giờ
        public string BookingDate { get; set; }  // yyyy-MM-dd
        public string? Note { get; set; }        // Ghi chú

        public string TransactionID { get; set; }
    }
}
