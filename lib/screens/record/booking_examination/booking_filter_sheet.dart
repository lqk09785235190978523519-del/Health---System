// lib/screens/health/booking_examination/booking_filter_sheet.dart

import 'package:flutter/material.dart';
import 'profile_select_screen.dart';

class BookingFilterSheet extends StatefulWidget {
  final String selectedProfile;
  final String? fromDate;
  final String? toDate;
  final String sort;
  final int userId;

  final Function(String, String?, String?, String) onChange;

  const BookingFilterSheet({
    super.key,
    required this.selectedProfile,
    required this.fromDate,
    required this.toDate,
    required this.sort,
    required this.userId,
    required this.onChange,
  });

  @override
  State<BookingFilterSheet> createState() => _BookingFilterSheetState();
}

class _BookingFilterSheetState extends State<BookingFilterSheet> {
  late String profile;
  late String? from;
  late String? to;
  late String sort;

  final Color umcBlue = const Color(0xFF0076FF);

  @override
  void initState() {
    super.initState();
    profile = widget.selectedProfile;
    from = widget.fromDate;
    to = widget.toDate;
    sort = widget.sort;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            Text("Bộ lọc",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: umcBlue,
                )),

            const SizedBox(height: 20),

            _filterTile(
              label: "Hồ sơ",
              value: profile == "all" ? "Tất cả" : profile,
              onTap: () async {
                final r = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileSelectScreen(userId: widget.userId),
                  ),
                );
                if (r != null) setState(() => profile = r);
              },
            ),

            const SizedBox(height: 15),

            Text("Sắp xếp",
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: umcBlue)),
            const SizedBox(height: 6),

            DropdownButtonFormField<String>(
              value: sort,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF3F6FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: const [
                DropdownMenuItem(value: "newest", child: Text("Mới nhất")),
                DropdownMenuItem(value: "oldest", child: Text("Cũ nhất")),
              ],
              onChanged: (v) => setState(() => sort = v!),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: umcBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Áp dụng",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                onPressed: () {
                  widget.onChange(profile, from, to, sort);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterTile({
    required String label,
    required String value,
    required Function() onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15)),
            const Spacer(),
            Text(value,
                style: const TextStyle(color: Colors.black54, fontSize: 14)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
