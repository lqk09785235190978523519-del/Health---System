using System;

namespace AppointmentsAPI.Mode
{
    public class HospitalAccount
    {
        public int AccountID { get; set; }
        public int? HospitalID { get; set; }  
        public string? Email { get; set; }    
        public string? PasswordHash { get; set; } 
        public DateTime? CreatedAt { get; set; }  
    }
}
