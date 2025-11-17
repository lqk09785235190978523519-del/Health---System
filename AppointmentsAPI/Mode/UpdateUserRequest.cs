namespace AppointmentsAPI.Mode
{
    public class UpdateUserRequest
    {
        public string? FullName { get; set; }
        public string? Email { get; set; }
        public string? Phone { get; set; }
        public string? Gender { get; set; }
        public DateTime? BirthDate { get; set; }
        public string? Avatar { get; set; }   // 🆕 thêm avatar
    }

}
