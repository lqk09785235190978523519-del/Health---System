namespace AppointmentsAPI.Mode
{
    public class WeightRecord
    {
        public int Id { get; set; }
        public string ProfileId { get; set; }
        public double Weight { get; set; }
        public double Height { get; set; }
        public double BMI { get; set; }
        public string Category { get; set; }
        public string? Note { get; set; }
        public DateTime MeasuredAt { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
