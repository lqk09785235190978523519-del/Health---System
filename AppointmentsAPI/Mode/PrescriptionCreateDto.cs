namespace AppointmentsAPI.Mode
{
    public class PrescriptionCreateDto
    {
        public int AppointmentID { get; set; }
        public List<PrescriptionItemDto> Medicines { get; set; }
    }
}