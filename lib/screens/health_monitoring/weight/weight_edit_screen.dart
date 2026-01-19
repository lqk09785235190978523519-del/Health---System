import 'package:flutter/material.dart';
import 'package:health_care_app/services/weight_service.dart';

// WHO BMI category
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

class WeightEditScreen extends StatefulWidget {
  final Map<String, dynamic> record;

  const WeightEditScreen({super.key, required this.record});

  @override
  State<WeightEditScreen> createState() => _WeightEditScreenState();
}

class _WeightEditScreenState extends State<WeightEditScreen> {
  late TextEditingController weight;
  late TextEditingController height;
  late TextEditingController note;

  late DateTime measuredAt;

  double? bmi;
  Map<String, dynamic>? bmiInfo;

  bool saving = false;

  @override
  void initState() {
    super.initState();

    weight = TextEditingController(text: widget.record["weight"].toString());
    height = TextEditingController(text: widget.record["height"].toString());
    note = TextEditingController(text: widget.record["note"] ?? "");

    measuredAt = DateTime.parse(widget.record["measuredAt"]);

    calculateBMI();
  }

  void calculateBMI() {
    final double w = double.tryParse(weight.text) ?? 0;
    final double h = double.tryParse(height.text) ?? 0;

    if (w == 0 || h == 0) {
      setState(() {
        bmi = null;
        bmiInfo = null;
      });
      return;
    }

    final double value = w / ((h / 100) * (h / 100));

    setState(() {
      bmi = double.parse(value.toStringAsFixed(2));
      bmiInfo = classifyBMI(bmi!);
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF007BFF);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("THÊM SỐ ĐO CÂN NẶNG",
            style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      // ------------- BODY ---------------
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _timeHeader(),

          const SizedBox(height: 14),

          _weightHeightCard(),

          const SizedBox(height: 18),

          _bmiResultCard(),

          const SizedBox(height: 18),

          _noteBox(),

          const SizedBox(height: 20),

          _actionButtons(primary),

          const SizedBox(height: 30),

          _bmiGuideSection(),
        ],
      ),
    );
  }

  // ================================
  // TIME HEADER
  // ================================
  Widget _timeHeader() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "${measuredAt.day.toString().padLeft(2, '0')}/${measuredAt.month.toString().padLeft(2, '0')}/${measuredAt.year}, "
                "${measuredAt.hour.toString().padLeft(2, '0')}:${measuredAt.minute.toString().padLeft(2, '0')}",
            style: const TextStyle(
              color: Colors.blue,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  // ================================
  // WEIGHT + HEIGHT CARD
  // ================================
  Widget _weightHeightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _measureBox("Cân nặng (kg)", weight)),
          const SizedBox(width: 14),
          Expanded(child: _measureBox("Chiều cao (cm)", height)),
        ],
      ),
    );
  }

  Widget _measureBox(String label, TextEditingController controller) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            onChanged: (_) => calculateBMI(),
            keyboardType: TextInputType.number,
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        )
      ],
    );
  }

  // ================================
  // BMI RESULT BOX
  // ================================
  Widget _bmiResultCard() {
    if (bmi == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bmiInfo!["color"].withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bmiInfo!["color"], width: 1.4),
      ),
      child: Column(
        children: [
          Text(
            "BMI của bạn là: ${bmi.toString()}",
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

  // ================================
  // NOTE BOX
  // ================================
  Widget _noteBox() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: TextField(
        controller: note,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: "Ghi chú sức khoẻ khi đo BMI...",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // ================================
  // ACTION BUTTONS
  // ================================
  Widget _actionButtons(Color primary) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: saving ? null : save,
            child: saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Cập nhật kết quả",
                style:
                TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 14),
        FloatingActionButton(
          backgroundColor: Colors.red,
          child: const Icon(Icons.delete, size: 26),
          onPressed: deleteRecord,
        )
      ],
    );
  }

  // ================================
  // BMI CATEGORY GUIDE
  // ================================
  Widget _bmiGuideSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CÁCH ĐÁNH GIÁ CHỈ SỐ BMI",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),

        _guideItem("Gầy độ III", "BMI < 16", Colors.blue),
        _guideItem("Gầy độ II", "16 ≤ BMI < 17", Colors.lightBlue),
        _guideItem("Gầy độ I", "17 ≤ BMI < 18.5", Colors.green),
        _guideItem("Bình thường", "18.5 ≤ BMI < 25", Colors.yellow.shade700),
        _guideItem("Thừa cân", "25 ≤ BMI < 30", Colors.orange),
        _guideItem("Béo phì độ I", "30 ≤ BMI < 35", Colors.red),
        _guideItem("Béo phì độ II", "35 ≤ BMI < 40", Colors.red.shade700),
        _guideItem("Béo phì độ III", "BMI > 40", Colors.purple),
      ],
    );
  }

  Widget _guideItem(String title, String range, Color c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
              child: Text(title,
                  style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
          Container(
            padding:
            const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(range,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          )
        ],
      ),
    );
  }

  // ================================
// SAVE
// ================================
  Future<void> save() async {
    setState(() => saving = true);

    final ok = await WeightService().updateRecord(
      id: widget.record["id"],
      profileId: widget.record["profileId"], // 🔥 BẮT BUỘC PHẢI GỬI
      weight: double.parse(weight.text),
      height: double.parse(height.text),
      bmi: bmi!,
      category: bmiInfo!["label"],
      note: note.text,
      measuredAt: measuredAt.toIso8601String(),
    );

    setState(() => saving = false);

    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật thất bại! Kiểm tra API.")),
      );
    }
  }

// ================================
// DELETE
// ================================
  Future<void> deleteRecord() async {
    final ok = await WeightService().deleteRecord(widget.record["id"]);
    if (ok) Navigator.pop(context, true);
  }
}
