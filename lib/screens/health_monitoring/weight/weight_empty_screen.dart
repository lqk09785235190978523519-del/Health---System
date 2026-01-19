import 'package:flutter/material.dart';
import 'package:health_care_app/services/weight_service.dart';
import 'weight_add_screen.dart';
import 'weight_main_screen.dart';

class WeightEmptyScreen extends StatefulWidget {
  final String profileId;
  final String fullName;

  const WeightEmptyScreen({
    super.key,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<WeightEmptyScreen> createState() => _WeightEmptyScreenState();
}

class _WeightEmptyScreenState extends State<WeightEmptyScreen> {
  List<dynamic> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /// 🔵 Load danh sách cân nặng
  void loadData() async {
    try {
      list = await WeightService().getList(widget.profileId);
    } catch (_) {}

    setState(() => loading = false);

    /// Nếu có dữ liệu → chuyển sang màn hình chính
    if (list.isNotEmpty) {
      Future.microtask(() {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WeightMainScreen(
              profileId: widget.profileId,
              fullName: widget.fullName,
            ),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF007BFF);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          widget.fullName,
          style: const TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : _buildEmptyUI(primary),
    );
  }

  /// ===========================
  /// UI hiển thị khi chưa có dữ liệu
  /// ===========================
  Widget _buildEmptyUI(Color primary) {
    return Stack(
      children: [
        // ❄ NỀN GRADIENT UMC
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFEAF4FF), Color(0xFFD6E9FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // 🎯 NỘI DUNG
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/icons/weight.jpg", // 👉 nhớ thêm icon này vào assets
                width: 120,
                height: 120,
              ),

              const SizedBox(height: 15),

              const Text(
                "Chưa có dữ liệu cân nặng!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 25),

              // 🔵 NÚT THÊM SỐ ĐO
              SizedBox(
                width: 260,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 24),
                  label: const Text(
                    "Thêm số đo",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 3,
                  ),
                  onPressed: _openAddScreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// ➕ Mở màn hình thêm lần đo
  void _openAddScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddWeightScreen(profileId: widget.profileId),
      ),
    );
  }
}
