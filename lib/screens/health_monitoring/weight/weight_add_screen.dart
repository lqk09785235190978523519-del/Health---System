import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_care_app/services/weight_service.dart';

// WHO BMI Category Extended (chuẩn theo hình)
Map<String, dynamic> classifyBMI(double bmi) {
  if (bmi < 16) return {"label": "Gầy độ III", "color": Colors.blue};
  if (bmi < 17) return {"label": "Gầy độ II", "color": Colors.lightBlue};
  if (bmi < 18.5) return {"label": "Gầy độ I", "color": Colors.green};
  if (bmi < 25) return {"label": "Bình thường", "color": Colors.yellow.shade700};
  if (bmi < 30) return {"label": "Thừa cân", "color": Colors.orange};
  if (bmi < 35) return {"label": "Béo phì độ I", "color": Colors.red};
  if (bmi < 40) return {"label": "Béo phì độ II", "color": Colors.red.shade700};
  return {"label": "Béo phì độ III", "color": Colors.purple};
}

class AddWeightScreen extends StatefulWidget {
  final String profileId;

  const AddWeightScreen({super.key, required this.profileId});

  @override
  State<AddWeightScreen> createState() => _AddWeightScreenState();
}

class _AddWeightScreenState extends State<AddWeightScreen> {
  final weight = TextEditingController();
  final height = TextEditingController();
  final note = TextEditingController();

  DateTime selectedTime = DateTime.now();

  double? bmi;
  Map<String, dynamic>? bmiInfo;

  bool saving = false;

  // ---------------------------------------------------
  //  TÍNH BMI
  // ---------------------------------------------------
  void calculateBMI() {
    final w = double.tryParse(weight.text);
    final h = double.tryParse(height.text);

    if (w == null || h == null || w == 0 || h == 0) {
      setState(() {
        bmi = null;
        bmiInfo = null;
      });
      return;
    }

    double bmiValue = w / ((h / 100) * (h / 100));

    setState(() {
      bmi = double.parse(bmiValue.toStringAsFixed(2));
      bmiInfo = classifyBMI(bmi!);
    });
  }

  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF007BFF);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.4,
        title: const Text(
          "THÊM SỐ ĐO CÂN NẶNG",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _timePicker(primary),
          const SizedBox(height: 18),

          _inputCard(),
          const SizedBox(height: 20),

          _bmiBox(),
          const SizedBox(height: 20),

          _noteBox(),
          const SizedBox(height: 28),

          _saveButton(primary),
          const SizedBox(height: 28),

          _bmiClassificationTable(),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  //  CHỌN NGÀY GIỜ
  // ---------------------------------------------------
  Widget _timePicker(Color primary) {
    return InkWell(
      onTap: pickDateTime,
      child: Row(
        children: [
          const Icon(Icons.calendar_month, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            DateFormat("dd/MM/yyyy, HH:mm").format(selectedTime),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.edit, size: 18, color: Colors.blue),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  //  INPUT CÂN NẶNG & CHIỀU CAO
  // ---------------------------------------------------
  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Cân nặng (kg) & Chiều cao (cm)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(child: _inputBox(weight, "Cân nặng (kg)")),
              const SizedBox(width: 14),
              Expanded(child: _inputBox(height, "Chiều cao (cm)")),
            ],
          )
        ],
      ),
    );
  }

  Widget _inputBox(TextEditingController c, String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: c,
        onChanged: (_) => calculateBMI(),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
        ),
      ),
    );
  }

  // ---------------------------------------------------
  //  BMI BOX
  // ---------------------------------------------------
  Widget _bmiBox() {
    if (bmi == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bmiInfo!["color"].withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: bmiInfo!["color"], width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            "BMI của bạn là: $bmi",
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: bmiInfo!["color"]),
          ),
          const SizedBox(height: 6),
          Text(
            bmiInfo!["label"],
            style: TextStyle(fontSize: 16, color: bmiInfo!["color"]),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  //  GHI CHÚ
  // ---------------------------------------------------
  Widget _noteBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: note,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: "Ghi chú sức khoẻ...",
          border: InputBorder.none,
        ),
      ),
    );
  }

  // ---------------------------------------------------
  //  NÚT LƯU
  // ---------------------------------------------------
  Widget _saveButton(Color primary) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: saving ? null : save,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: saving
            ? const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: Colors.white),
        )
            : const Text(
          "Lưu kết quả",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ---------------------------------------------------
  //  BẢNG PHÂN LOẠI BMI WHO
  // ---------------------------------------------------
  Widget _bmiClassificationTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CÁCH ĐÁNH GIÁ CHỈ SỐ BMI",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),

        _row("Gầy độ III", "BMI < 16", Colors.blue),
        _row("Gầy độ II", "16 ≤ BMI < 17", Colors.lightBlue),
        _row("Gầy độ I", "17 ≤ BMI < 18.5", Colors.green),
        _row("Bình thường", "18.5 ≤ BMI < 25", Colors.yellow.shade700),
        _row("Thừa cân", "25 ≤ BMI < 30", Colors.orange),
        _row("Béo phì độ I", "30 ≤ BMI < 35", Colors.red),
        _row("Béo phì độ II", "35 ≤ BMI < 40", Colors.red.shade700),
        _row("Béo phì độ III", "BMI > 40", Colors.purple),
      ],
    );
  }

  Widget _row(String label, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(range,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  //  SAVE
  // ---------------------------------------------------
  Future<void> save() async {
    if (bmi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vui lòng nhập đầy đủ dữ liệu!")));
      return;
    }

    setState(() => saving = true);

    final ok = await WeightService().addRecord(
      profileId: widget.profileId,
      weight: double.parse(weight.text),
      height: double.parse(height.text),
      bmi: bmi!,
      category: bmiInfo!["label"],
      measuredAt: selectedTime.toIso8601String(),
      note: note.text,
    );

    setState(() => saving = false);

    if (ok) Navigator.pop(context, true);
  }

  // ---------------------------------------------------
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
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }
}
