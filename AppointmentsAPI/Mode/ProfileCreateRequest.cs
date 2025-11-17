namespace AppointmentsAPI.Mode
{
    public class ProfileCreateRequest
    {
        public string? ProfileID { get; set; }
        public int UserID { get; set; }
        public int? HospitalID { get; set; }
        public string LastName { get; set; }
        public string FirstName { get; set; }
        public int? Age { get; set; }
        public string Gender { get; set; }
        public string Phone { get; set; }
        public string? Email { get; set; }
        public string? BirthDate { get; set; }
        public string? Address { get; set; }
    }
}
