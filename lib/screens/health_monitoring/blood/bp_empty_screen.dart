import 'package:flutter/material.dart';
import 'package:health_care_app/services/blood_pressure_service.dart';
import 'add_bp_screen.dart';
import 'bp_main_screen.dart';

class BpEmptyScreen extends StatefulWidget {
  final String profileId;
  final String fullName;

  const BpEmptyScreen({
    super.key,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<BpEmptyScreen> createState() => _BpEmptyScreenState();
}

class _BpEmptyScreenState extends State<BpEmptyScreen> {
  List<dynamic> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    try {
      list = await BloodPressureService().getList(widget.profileId);
    } catch (_) {}

    setState(() => loading = false);

    if (list.isNotEmpty) {
      Future.microtask(() {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BpMainScreen(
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
    const Color primary = Color(0xFF0064D2);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          widget.fullName,
          style: const TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : _buildEmptyUI(primary),
    );
  }

  Widget _buildEmptyUI(Color primary) {
    return Stack(
      children: [
        // Nền xanh nhạt + họa tiết
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFEAF4FF), Color(0xFFD6E9FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // Nội dung
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/blood_drop.png", // 👉 bạn thêm icon này
                width: 120,
                height: 120,
              ),
              const SizedBox(height: 10),

              const Text(
                "Không có dữ liệu!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 25),

              // Nút thêm số đo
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

  void _openAddScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddBpScreen(
          profileId: widget.profileId,
        ),
      ),
    );
  }
}
