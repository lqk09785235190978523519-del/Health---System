namespace AppointmentsAPI.Mode
{
    public class ResultViewModel
    {
        public int ResultID { get; set; }
        public int AppointmentID { get; set; }
        public string Diagnosis { get; set; }
        public string Prescription { get; set; }
        public string ResultText { get; set; }
        public string ResultImage { get; set; } // đường dẫn ảnh
        public DateTime CreatedAt { get; set; }
    }
}
