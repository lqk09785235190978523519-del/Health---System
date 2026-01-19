import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_care_app/services/blood_pressure_service.dart';

class AddBpScreen extends StatefulWidget {
  final String profileId;

  const AddBpScreen({super.key, required this.profileId});

  @override
  State<AddBpScreen> createState() => _AddBpScreenState();
}

class _AddBpScreenState extends State<AddBpScreen> {
  final systolic = TextEditingController();
  final diastolic = TextEditingController();
  final pulse = TextEditingController();
  final note = TextEditingController();

  DateTime selectedTime = DateTime.now();
  bool saving = false;

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0066CC);
    const Color pulseColor = Color(0xFFE91E63);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          "THÊM SỐ ĐO HUYẾT ÁP",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ================= TIME SELECTOR =================
          InkWell(
            onTap: pickDateTime,
            child: Row(
              children: [
                const Icon(Icons.calendar_month, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  DateFormat("dd/MM/yyyy, HH:mm").format(selectedTime),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit, size: 18, color: Colors.blue),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================ CARD SYSTOLIC / DIASTOLIC ================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blue, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.monitor_heart, color: Colors.blue, size: 28),
                    SizedBox(width: 10),
                    Text(
                      "Tâm thu / Tâm trương",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: _bigInput(systolic, "Tâm thu")),
                    const SizedBox(width: 20),
                    Expanded(child: _bigInput(diastolic, "Tâm trương")),
                  ],
                ),

                const SizedBox(height: 10),
                const Text("mmHg", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================= CARD PULSE =================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pulseColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: pulseColor.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.favorite, color: Color(0xFFE91E63), size: 28),
                    SizedBox(width: 10),
                    Text(
                      "Mạch",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE91E63),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _bigInput(pulse, "Mạch"),

                const SizedBox(height: 10),
                const Text("lần/phút", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================= NOTE INPUT =================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: TextField(
              controller: note,
              maxLines: 3,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Ghi chú lần đo…",
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ================= SAVE BUTTON =================
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saving ? null : save,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                "Cập nhật kết quả",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================

  Widget _bigInput(TextEditingController c, String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: c,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
        ),
        keyboardType: TextInputType.number,
      ),
    );
  }

  Future<void> pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedTime),
    );

    if (time == null) return;

    setState(() {
      selectedTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> save() async {
    if (systolic.text.isEmpty ||
        diastolic.text.isEmpty ||
        pulse.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nhập đầy đủ thông tin!")),
      );
      return;
    }

    setState(() => saving = true);

    final ok = await BloodPressureService().addRecord(
      profileId: widget.profileId,
      systolic: int.parse(systolic.text),
      diastolic: int.parse(diastolic.text),
      pulse: int.parse(pulse.text),
      note: note.text,
      measuredAt: selectedTime.toIso8601String(),
    );

    setState(() => saving = false);

    if (ok) Navigator.pop(context, true);
  }
}
