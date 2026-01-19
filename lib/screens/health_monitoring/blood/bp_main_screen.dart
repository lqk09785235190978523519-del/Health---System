// ------------------------------------------------------
//  bp_main_screen.dart — FULL UI chuẩn UMC Care
//  Phần 1 / 3
// ------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:health_care_app/services/blood_pressure_service.dart';
import 'package:intl/intl.dart';
import 'add_bp_screen.dart';
import 'bp_edit_screen.dart';
import 'package:fl_chart/fl_chart.dart';

// 🎨 Màu chuẩn UMC Care
const Color umcBlue = Color(0xFF007BFF);
const Color umcLightBlue = Color(0xFFEAF4FF);
const Color umcRed = Color(0xFFE53935);
const Color umcGray = Color(0xFF9E9E9E);

// =========================
// PHÂN LOẠI MẠCH THEO Y HỌC
// =========================
Map<String, dynamic> getPulseComment(int pulse) {
  if (pulse < 60) {
    return {
      "title": "Mạch thấp",
      "color": Colors.blue,
      "message":
      "Nhịp tim thấp hơn mức bình thường (Bradycardia). Nếu kèm chóng mặt hoặc mệt, bạn nên kiểm tra.",
    };
  }

  if (pulse <= 100) {
    return {
      "title": "Mạch bình thường",
      "color": Colors.green,
      "message": "Nhịp tim ổn định, nằm trong phạm vi an toàn.",
    };
  }

  return {
    "title": "Mạch cao",
    "color": Colors.red,
    "message":
    "Nhịp tim cao hơn mức bình thường (Tachycardia). Nếu kéo dài, hãy đến bác sĩ tim mạch kiểm tra.",
  };
}


class BpMainScreen extends StatefulWidget {
  final String profileId;
  final String fullName;

  const BpMainScreen({
    super.key,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<BpMainScreen> createState() => _BpMainScreenState();
}

class _BpMainScreenState extends State<BpMainScreen>
    with SingleTickerProviderStateMixin {
  late TabController tab;

  List<dynamic> records = [];
  Map<String, dynamic> stats = {};
  Map<String, dynamic>? pulseInfo;
  bool loading = true;

  String chartType = "bp"; // bp = huyết áp, pulse = mạch

  @override
  void initState() {
    super.initState();
    tab = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);

    records = await BloodPressureService().getList(widget.profileId);
    if (records.isNotEmpty) {
      final latestPulse = records.first["pulse"];
      pulseInfo = getPulseComment(latestPulse);
    } else {
      pulseInfo = null;
    }
    stats = await BloodPressureService().getStats(widget.profileId);

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: umcLightBlue,

      // ---------------------- APPBAR ----------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              "SỐ ĐO HUYẾT ÁP",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.fullName,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            )
          ],
        ),
        bottom: TabBar(
          controller: tab,
          labelColor: umcBlue,
          unselectedLabelColor: umcGray,
          indicatorColor: umcBlue,
          tabs: const [
            Tab(text: "Biểu đồ sức khỏe"),
            Tab(text: "Lịch sử đo"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: umcBlue, size: 28),
            onPressed: () async {
              final ok = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddBpScreen(profileId: widget.profileId),
                ),
              );
              if (ok == true) _load();
            },
          )
        ],
      ),

      // ---------------------- BODY ------------------------
      body: loading
          ? const Center(child: CircularProgressIndicator(color: umcBlue))
          : TabBarView(
        controller: tab,
        children: [
          _chartTab(),
          _historyTab(),
        ],
      ),
    );
  }

  // ===========================================================
// 🔵 PHÂN LOẠI HUYẾT ÁP (Chuẩn WHO/ESC 2023)
// ===========================================================
  String classifyBloodPressure(int sys, int dia) {
    if (sys < 120 && dia < 80) {
      return "Huyết áp tối ưu – rất tốt 👍";
    }
    if (sys < 130 && dia < 85) {
      return "Huyết áp bình thường 🙂";
    }
    if (sys < 140 && dia < 90) {
      return "Huyết áp cao bình thường ⚠️";
    }
    if (sys < 160 || dia < 100) {
      return "Tăng huyết áp độ 1 – nên theo dõi thường xuyên ⚠️";
    }
    if (sys < 180 || dia < 110) {
      return "Tăng huyết áp độ 2 – nên khám bác sĩ 🩺";
    }
    if (sys >= 180 || dia >= 110) {
      return "Tăng huyết áp độ 3 – rất nguy hiểm 🚨";
    }
    if (sys >= 140 && dia < 90) {
      return "Tăng huyết áp tâm thu đơn độc ⚠️";
    }

    return "Không xác định.";
  }

  Widget buildBpComment() {
    if (records.isEmpty) return const SizedBox();

    final last = records.last;
    final int sys = last["systolic"];
    final int dia = last["diastolic"];

    final comment = classifyBloodPressure(sys, dia);

    Color boxColor = Colors.white;
    Color leftColor = Colors.grey;

    // Màu chẩn đoán
    if (comment.contains("tối ưu")) {
      leftColor = Colors.green;
    } else if (comment.contains("bình thường")) {
      leftColor = Colors.blue;
    } else if (comment.contains("cao bình thường")) {
      leftColor = Colors.orange;
    } else if (comment.contains("độ 1")) {
      leftColor = Colors.deepOrange;
    } else if (comment.contains("độ 2")) {
      leftColor = Colors.redAccent;
    } else if (comment.contains("độ 3")) {
      leftColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 60,
            decoration: BoxDecoration(
              color: leftColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Text(
              comment,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          )
        ],
      ),
    );
  }
  // ============================================
  // TAB 1 — BIỂU ĐỒ SỨC KHỎE
  // ============================================

  Widget _chartTab() {
    if (records.isEmpty) {
      return _emptyChartUI();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 10),

        // ----------------- TITLE: Tâm thu / Tâm trương – Mạch -----------------
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _chartSwitch("bp", "TÂM THU / TÂM TRƯƠNG"),
            const SizedBox(width: 10),
            _chartSwitch("pulse", "MẠCH"),
          ],
        ),

        const SizedBox(height: 20),

        // ----------------- MIN/MAX BOARDS -----------------
        if (chartType == "bp") _bpMinMaxBox(),
        if (chartType == "pulse") _pulseMinMaxBox(),

        const SizedBox(height: 20),


        // ----------------- BIỂU ĐỒ -----------------
        SizedBox(
          height: 270,
          child: chartType == "bp"
              ? _buildBpLineChart()
              : _buildPulseLineChart(),
        ),

        // ----------------- NHẬN XÉT HUYẾT ÁP -----------------
        if (chartType == "bp") buildBpComment(),

        // ==============================
        // 🔵 NHẬN XÉT MẠCH (Pulse Comment)
        // ==============================
        if (chartType == "pulse" && pulseInfo != null) ...[
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pulseInfo!["color"].withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: pulseInfo!["color"], width: 1.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info, color: pulseInfo!["color"], size: 26),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pulseInfo!["title"],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: pulseInfo!["color"],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pulseInfo!["message"],
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 30),
      ],
    );
  }

  // ============================
  // Button chuyển loại biểu đồ
  // ============================
  Widget _chartSwitch(String type, String label) {
    final bool active = chartType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => chartType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? umcBlue : Colors.white,
            border: Border.all(color: active ? umcBlue : umcGray),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : umcGray,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================
  // BOX MIN/MAX — Huyết áp
  // ============================
  Widget _bpMinMaxBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _minMaxRow("Tâm thu", stats["systolicMin"], stats["systolicMax"], umcBlue),
        const SizedBox(height: 10),
        _minMaxRow("Tâm trương", stats["diastolicMin"], stats["diastolicMax"], umcBlue),
      ],
    );
  }

  // ============================
  // BOX MIN/MAX — Mạch
  // ============================
  Widget _pulseMinMaxBox() {
    return _minMaxRow("Mạch", stats["pulseMin"], stats["pulseMax"], umcRed);
  }

  // ============================
  // Component row min/max
  // ============================
  Widget _minMaxRow(String title, dynamic min, dynamic max, Color color) {
    min = min ?? "--";
    max = max ?? "--";

    return Row(
      children: [
        Expanded(
          child: _minMaxCard("$title\nThấp nhất", min.toString(), color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _minMaxCard("$title\nCao nhất", max.toString(), color),
        ),
      ],
    );
  }

  Widget _minMaxCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(color: umcGray, fontSize: 13, height: 1.3)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          )
        ],
      ),
    );
  }

  // ============================
  // UI khi chưa có dữ liệu
  // ============================
  Widget _emptyChartUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.monitor_heart, size: 80, color: umcBlue),
          const SizedBox(height: 20),
          const Text(
            "Chưa có dữ liệu đo",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // BIỂU ĐỒ HUYẾT ÁP — LineChart
  // ======================================================

  Widget _buildBpLineChart() {
    final spotsSys = <FlSpot>[];
    final spotsDia = <FlSpot>[];

    for (int i = 0; i < records.length; i++) {
      spotsSys.add(FlSpot(i.toDouble(), records[i]["systolic"].toDouble()));
      spotsDia.add(FlSpot(i.toDouble(), records[i]["diastolic"].toDouble()));
    }

    return LineChart(
      LineChartData(
        minY: 40,
        maxY: 200,
        gridData: FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: _bpBottomTitles,
              interval: 1,
            ),
          ),
        ),

        lineBarsData: [
          LineChartBarData(
            spots: spotsSys,
            isCurved: true,
            color: umcBlue,
            barWidth: 4,
            dotData: const FlDotData(show: true),
          ),
          LineChartBarData(
            spots: spotsDia,
            isCurved: true,
            color: Colors.lightBlueAccent,
            barWidth: 4,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  // BOTTOM LABEL DATE
  Widget _bpBottomTitles(double value, TitleMeta meta) {
    if (value.toInt() >= records.length) return Container();

    final r = records[value.toInt()];
    final dt = DateFormat("dd/MM").format(DateTime.parse(r["measuredAt"]));

    return Text(dt, style: const TextStyle(fontSize: 11));
  }

  // ======================================================
  // BIỂU ĐỒ MẠCH — LineChart (Màu đỏ)
  // ======================================================

  Widget _buildPulseLineChart() {
    final spots = <FlSpot>[];

    for (int i = 0; i < records.length; i++) {
      spots.add(FlSpot(i.toDouble(), records[i]["pulse"].toDouble()));
    }

    return LineChart(
      LineChartData(
        minY: 40,
        maxY: 150,

        gridData: FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: _bpBottomTitles,
              interval: 1,
            ),
          ),
        ),

        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: umcRed,
            barWidth: 4,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  // ============================================
  // TAB 2 — LỊCH SỬ ĐO
  // ============================================

  Widget _historyTab() {
    if (records.isEmpty) {
      return const Center(child: Text("Chưa có dữ liệu đo"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: records.length,
      itemBuilder: (_, i) {
        final r = records[i];
        final dt = DateFormat("HH:mm dd/MM/yyyy")
            .format(DateTime.parse(r["measuredAt"]));

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            children: [
              // --- HUYẾT ÁP ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${r["systolic"]}",
                    style: const TextStyle(
                        color: umcBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 26),
                  ),
                  Text(
                    "${r["diastolic"]}",
                    style: const TextStyle(
                        color: Colors.lightBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 22),
                  ),
                ],
              ),

              const SizedBox(width: 16),

              // --- Mạch ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.circle, size: 10, color: umcRed),
                      const SizedBox(width: 6),
                      Text(
                        "${r["pulse"]} BPM",
                        style: const TextStyle(
                            color: umcRed,
                            fontSize: 17,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(dt, style: const TextStyle(color: umcGray)),
                ],
              ),

              const Spacer(),

              IconButton(
                icon: const Icon(Icons.edit, color: umcBlue),
                onPressed: () async {
                  final ok = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BpEditScreen(record: r),
                    ),
                  );
                  if (ok == true) _load();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

