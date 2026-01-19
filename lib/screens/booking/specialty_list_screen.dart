// lib/screens/booking/specialty_list_screen.dart
import 'package:flutter/material.dart';
import '../../utils/data_utils.dart';
import '../../utils/format_utils.dart';
import '../../services/department_service.dart';
import 'specialty_detail_screen.dart';
import 'select_date_screen.dart';

class SpecialtyListScreen extends StatefulWidget {
  final dynamic profile;

  const SpecialtyListScreen({super.key, required this.profile});

  @override
  State<SpecialtyListScreen> createState() => _SpecialtyListScreenState();
}

class _SpecialtyListScreenState extends State<SpecialtyListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Color primary = const Color(0xFF0077B6);

  List<Map<String, dynamic>> specialties = [];
  bool loading = true;
  String? error;

  bool get isSelectMode => (ModalRoute.of(context)?.settings.arguments == "select");

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    try {
      final svc = DepartmentService();
      final data = await svc.fetchDepartments();

      setState(() {
        specialties = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = "Không tải được chuyên khoa.\n$e";
        loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get filteredSpecialties {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return specialties;
    return specialties.where((sp) {
      final name = getStr(sp, ['DepartmentName', 'departmentName', 'name']).toLowerCase();
      return name.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        title: const Text("Chọn chuyên khoa", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)))
          : Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.blue.shade50,
            child: Text("Hồ sơ: ${getStr(widget.profile, ['fullName', 'FullName'])}", style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          // Search box
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Tìm kiếm chuyên khoa...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            ),
          ),

          // list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: filteredSpecialties.length,
              itemBuilder: (context, index) {
                final sp = filteredSpecialties[index];
                final name = getStr(sp, ['DepartmentName', 'departmentName', 'name']);
                final note = getStr(sp, ['Description', 'description', 'note']);
                final price = getInt(sp, ['Price', 'price']) ?? 0;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black12.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3))]),
                  child: ListTile(
                    onTap: () {
                      if (isSelectMode) {
                        Navigator.pop(context, sp);
                      } else {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => SelectDateScreen(profile: widget.profile, specialty: sp)));
                      }
                    },
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: primary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.local_hospital, color: Color(0xFF0077B6)),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: note.isNotEmpty ? Text(note, style: const TextStyle(color: Colors.grey)) : null,
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(formatPrice(price), style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => SpecialtyDetailScreen(specialty: sp, profile: widget.profile)));
                        },
                        child: const Icon(Icons.info_outline, color: Colors.grey, size: 26),
                      )
                    ]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
