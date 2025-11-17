namespace AppointmentsAPI.Mode
{
    public class RegisterRequest
    {
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Password { get; set; }
        public string? Phone { get; set; }
        public string? Gender { get; set; }
        public string? Avatar { get; set; }

    }
}
