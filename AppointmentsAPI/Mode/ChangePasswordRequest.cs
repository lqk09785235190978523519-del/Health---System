namespace AppointmentsAPI.Mode
{
    public class ChangePasswordRequest
    {
        public int UserId { get; set; }
        public string NewPassword { get; set; }
    }
}
