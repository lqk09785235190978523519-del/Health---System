namespace AppointmentsAPI.Mode
{
    public class BookingModel
    {
        public int BookingID { get; set; }
        public int UserID { get; set; }
        public string ProfileID { get; set; }
        public int ScheduleID { get; set; }
        public int TimeSlotID { get; set; }
        public DateTime BookingDate { get; set; }
        public string Note { get; set; }
        public string Status { get; set; }
        public int AppointmentID { get; set; }
        public string SpecialtyName { get; set; }
        public string DoctorName { get; set; }
        public string Room { get; set; }
        public int Price { get; set; }
        public string StartTime { get; set; }
        public string EndTime { get; set; }
        public string CreatedAt { get; set; }
    }
}
