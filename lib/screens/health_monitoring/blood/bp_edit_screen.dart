import 'package:flutter/material.dart';
import 'package:health_care_app/services/blood_pressure_service.dart';

class BpEditScreen extends StatefulWidget {
  final Map<String, dynamic> record;

  const BpEditScreen({super.key, required this.record});

  @override
  State<BpEditScreen> createState() => _BpEditScreenState();
}

class _BpEditScreenState extends State<BpEditScreen> {
  late TextEditingController systolic;
  late TextEditingController diastolic;
  late TextEditingController pulse;
  late TextEditingController note;

  late DateTime measuredAt;

  bool saving = false;

  @override
  void initState() {
    super.initState();

    systolic = TextEditingController(text: widget.record["systolic"].toString());
    diastolic = TextEditingController(text: widget.record["diastolic"].toString());
    pulse = TextEditingController(text: widget.record["pulse"].toString());
    note = TextEditingController(text: widget.record["note"] ?? "");

    measuredAt = DateTime.parse(widget.record["measuredAt"]);
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0066CC);
    const Color red = Color(0xFFEF5350);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          "Chỉnh sửa số đo",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: deleteRecord,
          )
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // ======================
          //   BOX TÂM THU / TÂM TRƯƠNG
          // ======================
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  color: Colors.black12.withOpacity(0.05),
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.monitor_heart, color: primary, size: 26),
                    SizedBox(width: 8),
                    Text(
                      "Tâm thu / Tâm trương",
                      style: TextStyle(
                        color: primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 18),

                // HÀNG INPUT
                Row(
                  children: [
                    Expanded(child: _valueBox("Tâm thu", systolic, primary)),
                    const SizedBox(width: 12),
                    Expanded(child: _valueBox("Tâm trương", diastolic, primary)),
                  ],
                )
              ],
            ),
          ),

          // ======================
          //   BOX MẠCH
          // ======================
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  color: Colors.black12.withOpacity(0.05),
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.favorite, color: red, size: 26),
                    SizedBox(width: 8),
                    Text(
                      "Mạch",
                      style: TextStyle(
                        color: red,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 18),

                _valueBox("Mạch (BPM)", pulse, red),
              ],
            ),
          ),

          // ======================
          //   GHI CHÚ
          // ======================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  color: Colors.black12.withOpacity(0.05),
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: TextField(
              controller: note,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Ghi chú",
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 26),

          // ======================
          //   BUTTON CẬP NHẬT
          // ======================
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: saving ? null : save,
              child: saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                "Cập nhật kết quả",
                style: TextStyle(fontSize: 17),
              ),
            ),
          )
        ],
      ),
    );
  }

  // 🌟 Ô nhập kiểu hiển thị giống UMC Care
  Widget _valueBox(String label, TextEditingController c, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: c,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: 28,
                color: color,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                labelText: label,
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===============================
  //   SAVE
  // ===============================
  Future<void> save() async {
    setState(() => saving = true);

    final ok = await BloodPressureService().updateRecord(
      id: widget.record["id"],
      systolic: int.parse(systolic.text),
      diastolic: int.parse(diastolic.text),
      pulse: int.parse(pulse.text),
      note: note.text,
      measuredAt: measuredAt.toIso8601String(),
    );

    setState(() => saving = false);

    if (ok) Navigator.pop(context, true);
  }

  // ===============================
  //   DELETE
  // ===============================
  Future<void> deleteRecord() async {
    final ok = await BloodPressureService().deleteRecord(widget.record["id"]);
    if (ok) Navigator.pop(context, true);
  }
}
