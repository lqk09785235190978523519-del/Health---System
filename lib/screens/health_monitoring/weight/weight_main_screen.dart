import 'package:flutter/material.dart';
import 'package:health_care_app/services/weight_service.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import 'weight_add_screen.dart';
import 'weight_edit_screen.dart';

// ==========================
// 🎨 COLORS
// ==========================
const Color colorWeight = Color(0xFF007BFF);   // Xanh – Weight
const Color colorHeight = Color(0xFF9C27B0);   // Tím – Height
const Color colorBMI = Color(0xFFE53935);      // Đỏ – BMI
const Color umcGray = Color(0xFF9E9E9E);
const Color umcLightBlue = Color(0xFFEAF4FF);

class WeightMainScreen extends StatefulWidget {
  final String profileId;
  final String fullName;

  const WeightMainScreen({
    super.key,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<WeightMainScreen> createState() => _WeightMainScreenState();
}

class _WeightMainScreenState extends State<WeightMainScreen>
    with SingleTickerProviderStateMixin {
  late TabController tab;

  List<dynamic> records = [];
  Map<String, dynamic> stats = {};

  bool loading = true;

  String chartType = "weight"; // weight / height / bmi

  @override
  void initState() {
    super.initState();
    tab = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);

    records = await WeightService().getList(widget.profileId);
    stats = await WeightService().getStats(widget.profileId);

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: umcLightBlue,
      appBar: _buildAppBar(),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: colorWeight))
          : TabBarView(
        controller: tab,
        children: [
          _chartTab(),
          _historyTab(),
        ],
      ),
    );
  }

  // ---------------------- APPBAR --------------------------
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      centerTitle: true,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Column(
        children: [
          const Text(
            "SỐ ĐO CÂN NẶNG",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            widget.fullName,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          )
        ],
      ),
      bottom: TabBar(
        controller: tab,
        labelColor: colorWeight,
        unselectedLabelColor: umcGray,
        indicatorColor: colorWeight,
        tabs: const [
          Tab(text: "Biểu đồ sức khoẻ"),
          Tab(text: "Lịch sử đo"),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add, color: colorWeight),
          onPressed: () async {
            final ok = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddWeightScreen(profileId: widget.profileId),
              ),
            );
            if (ok == true) _load();
          },
        )
      ],
    );
  }

  // ============================================================
  // TAB 1 — BIỂU ĐỒ
  // ============================================================
  Widget _chartTab() {
    if (records.isEmpty) return _emptyChartUI();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ----------- SELECT CHART TYPE (3 BUTTONS) ----------
        Row(
          children: [
            _chartSwitch("weight", "Cân nặng"),
            const SizedBox(width: 8),
            _chartSwitch("height", "Chiều cao"),
            const SizedBox(width: 8),
            _chartSwitch("bmi", "BMI"),
          ],
        ),

        const SizedBox(height: 20),

        _minMaxBox(),

        const SizedBox(height: 20),

        SizedBox(
          height: 260,
          child: _buildChart(),
        ),

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _chartSwitch(String type, String label) {
    bool active = chartType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => chartType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? _chartColor(type) : Colors.white,
            border: Border.all(color: _chartColor(type)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : _chartColor(type),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _chartColor(String type) {
    if (type == "weight") return colorWeight;
    if (type == "height") return colorHeight;
    return colorBMI;
  }

  // ============================================================
  // MIN–MAX BOX
  // ============================================================
  Widget _minMaxBox() {
    String minKey = chartType == "weight"
        ? "weightMin"
        : chartType == "height"
        ? "heightMin"
        : "bmiMin";

    String maxKey = chartType == "weight"
        ? "weightMax"
        : chartType == "height"
        ? "heightMax"
        : "bmiMax";

    dynamic min = stats[minKey] ?? "--";
    dynamic max = stats[maxKey] ?? "--";

    return Row(
      children: [
        Expanded(child: _valueBox("Thấp", min)),
        const SizedBox(width: 12),
        Expanded(child: _valueBox("Cao", max)),
      ],
    );
  }

  Widget _valueBox(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: umcGray)),
          const SizedBox(height: 6),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _chartColor(chartType),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD CHART
  // ============================================================
  Widget _buildChart() {
    if (records.isEmpty) return Container();

    final List<FlSpot> spots = [];
    double minValue = 99999;
    double maxValue = -99999;

    for (int i = 0; i < records.length; i++) {
      double v = chartType == "weight"
          ? records[i]["weight"].toDouble()
          : chartType == "height"
          ? records[i]["height"].toDouble()
          : records[i]["bmi"].toDouble();

      spots.add(FlSpot(i.toDouble(), v));

      // tính min/max thực tế để scale biểu đồ đẹp hơn
      if (v < minValue) minValue = v;
      if (v > maxValue) maxValue = v;
    }

    // 🔥 Tạo khoảng giãn để nhìn rõ sự thay đổi
    double rangePadding = (maxValue - minValue).abs() * 0.3;
    if (rangePadding == 0) rangePadding = maxValue * 0.2;

    final double finalMinY = (minValue - rangePadding);
    final double finalMaxY = (maxValue + rangePadding);

    return LineChart(
      LineChartData(
        minY: finalMinY,
        maxY: finalMaxY,

        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: (finalMaxY - finalMinY) / 6,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withOpacity(0.25),
            dashArray: [6, 4],
            strokeWidth: 1,
          ),
        ),

        borderData: FlBorderData(show: false),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (finalMaxY - finalMinY) / 4,
              reservedSize: 38,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              interval: 1,
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= records.length) return Container();
                final dt = DateFormat("dd/MM").format(
                  DateTime.parse(records[value.toInt()]["measuredAt"]),
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    dt,
                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                );
              },
            ),
          ),
        ),

        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.25,

            color: _chartColor(chartType),
            barWidth: 5,

            // 🔵 Dot lớn, dễ nhìn
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, p, bar, index) {
                return FlDotCirclePainter(
                  radius: 5.5,
                  color: Colors.white,
                  strokeWidth: 3,
                  strokeColor: _chartColor(chartType),
                );
              },
            ),

            // 🔥 Gradient nhẹ cho line
            gradient: LinearGradient(
              colors: [
                _chartColor(chartType).withOpacity(1),
                _chartColor(chartType).withOpacity(0.6),
              ],
            ),

            // 🔥 Shadow dưới đường biểu đồ giúp nổi bật
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _chartColor(chartType).withOpacity(0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  // ============================================================
  // EMPTY UI
  // ============================================================
  Widget _emptyChartUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.monitor_weight, size: 80, color: colorWeight),
          SizedBox(height: 12),
          Text("Chưa có dữ liệu cân nặng"),
        ],
      ),
    );
  }

  // ============================================================
  // TAB 2 — LỊCH SỬ
  // ============================================================
  Widget _historyTab() {
    if (records.isEmpty) {
      return const Center(child: Text("Chưa có dữ liệu"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      itemBuilder: (_, i) {
        final r = records[i];
        final dt =
        DateFormat("HH:mm dd/MM/yyyy").format(DateTime.parse(r["measuredAt"]));

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${r["weight"]} kg",
                    style: const TextStyle(
                      color: colorWeight,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${r["height"]} cm",
                    style: const TextStyle(
                      color: colorHeight,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "BMI: ${r["bmi"]}",
                    style: const TextStyle(
                      color: colorBMI,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(dt, style: const TextStyle(color: umcGray))),
              IconButton(
                icon: const Icon(Icons.edit, color: colorWeight),
                onPressed: () async {
                  final ok = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WeightEditScreen(record: r),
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
