namespace AppointmentsAPI.Mode
{
    public class Result
    {
        public int ResultID { get; set; }
        public int AppointmentID { get; set; }
        public string Diagnosis { get; set; }
        public string Prescription { get; set; }
        public string ResultText { get; set; }
        public IFormFile ResultImage { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
