namespace AppointmentsAPI.Mode
{
    public class PaymentRequest
    {
        public int AppointmentID { get; set; }

        // BookingID có thể NULL
        public int? BookingID { get; set; }

        public int UserID { get; set; }

        public int Amount { get; set; }

        public string? Method { get; set; }

        public string? TransactionID { get; set; }
    }
}
