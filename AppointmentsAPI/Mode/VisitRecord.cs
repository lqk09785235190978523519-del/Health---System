namespace AppointmentsAPI.Mode
{
    public class VisitRecord
    {
        public int AppointmentID { get; set; }
        public string AppointmentDate { get; set; }
        public string SpecialtyName { get; set; }
        public string DoctorName { get; set; }
        public string Room { get; set; }
        public string Diagnosis { get; set; }
        public string Prescription { get; set; }
        public string ResultText { get; set; }
        public List<string> ResultImages { get; set; } = new();
    }

}
