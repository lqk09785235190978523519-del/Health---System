namespace AppointmentsAPI.Mode
{
    public class BloodPressureRecord
    {
        public int Id { get; set; }
        public string ProfileId { get; set; } = "";
        public int Systolic { get; set; }
        public int Diastolic { get; set; }
        public int Pulse { get; set; }
        public DateTime MeasuredAt { get; set; }
        public string? Note { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
