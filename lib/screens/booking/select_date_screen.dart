// lib/screens/booking/select_date_screen.dart
import 'package:flutter/material.dart';
import 'select_time_doctor_screen.dart';
import 'package:health_care_app/utils/data_utils.dart';

class SelectDateScreen extends StatefulWidget {
  final dynamic profile;
  final Map<String, dynamic> specialty;

  const SelectDateScreen({
    super.key,
    required this.profile,
    required this.specialty,
  });

  @override
  State<SelectDateScreen> createState() => _SelectDateScreenState();
}

class _SelectDateScreenState extends State<SelectDateScreen> {
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDate;

  final Color primary = const Color(0xFF0077B6);

  bool get isSelectMode =>
      (ModalRoute.of(context)?.settings.arguments == "select");

  // Ngày lễ (ví dụ) — mở rộng nếu cần
  final Set<String> holidays = {
    '2025-01-01',
    '2025-01-25',
    '2025-01-27',
    '2025-04-07',
    '2025-04-30',
    '2025-05-01',
    '2025-09-02',
  };

  bool _isHoliday(DateTime d) {
    final key =
        "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    return holidays.contains(key);
  }

  void _prevMonth() {
    setState(() =>
    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1));
  }

  void _nextMonth() {
    setState(() =>
    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1));
  }

  // Progress bar (shared visual)
  Widget _stepProgress() {
    final steps = [
      {"icon": Icons.person, "label": "Hồ sơ"},
      {"icon": Icons.medical_services_outlined, "label": "Chuyên khoa"},
      {"icon": Icons.calendar_today, "label": "Ngày"},
      {"icon": Icons.access_time, "label": "Giờ"},
      {"icon": Icons.wallet, "label": "Thanh toán"},
    ];

    final activeColor = const Color(0xFF0077B6);
    final inactiveColor = Colors.grey.shade400;
    int currentStep = 3;

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            _stepIcon(
              steps[i]["icon"] as IconData,
              i < currentStep,           // Tự động active theo step
              activeColor,
              inactiveColor,
            ),

            // Line nối giữa các bước
            if (i < steps.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  color: Colors.grey.shade300,
                ),
              ),
          ],
        ],
      ),
    );
  }


  Widget _stepIcon(
      IconData icon,
      bool active,
      Color activeColor,
      Color inactiveColor,
      ) {
    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: active
            ? activeColor.withOpacity(0.12)
            : inactiveColor.withOpacity(0.15),
        border: Border.all(
          color: active ? activeColor : inactiveColor,
          width: 2,
        ),
      ),
      child: Icon(
        icon,
        color: active ? activeColor : inactiveColor,
        size: 18,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final maxDate = today.add(const Duration(days: 21)); // tối đa 3 tuần

    final monthYear =
        "${_currentMonth.month.toString().padLeft(2, '0')} – ${_currentMonth.year}";
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final weekdayOfFirst =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    final offset = weekdayOfFirst % 7;

    final List<Widget> dayWidgets = [];

    for (int i = 0; i < offset; i++) dayWidgets.add(const SizedBox());

    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, d);

      final isHoliday = _isHoliday(date);
      final isSunday = date.weekday == DateTime.sunday; // CN -> không khả dụng
      final isOutOfRange = date.isBefore(DateTime(today.year, today.month, today.day)) ||
          date.isAfter(DateTime(maxDate.year, maxDate.month, maxDate.day));
      final isSelected = _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;

      Color bgColor;
      Color textColor;

      if (isOutOfRange || isSunday) {
        bgColor = Colors.grey.shade300; // không khả dụng (bao gồm CN)
        textColor = Colors.grey.shade700;
      } else if (isHoliday) {
        bgColor = Colors.orange.shade200; // ngày lễ
        textColor = Colors.black;
      } else if (isSelected) {
        bgColor = primary; // đang chọn
        textColor = Colors.white;
      } else {
        bgColor = const Color(0xFFE0F0FF); // ngày trống
        textColor = Colors.black;
      }

      dayWidgets.add(
        GestureDetector(
          onTap: (!isOutOfRange && !isHoliday && !isSunday)
              ? () => setState(() => _selectedDate = date)
              : null,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ["CN", "T2", "T3", "T4", "T5", "T6", "T7"][date.weekday % 7],
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 11, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(d.toString(),
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),
      appBar: AppBar(
        title: const Text("Chọn ngày khám", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: _stepProgress()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: _prevMonth),
              Expanded(child: Text(monthYear, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primary))),
              IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: _nextMonth),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
              Text("CN", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T2", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T3", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T4", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T5", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T6", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("T7", style: TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
          const SizedBox(height: 8),
          Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: GridView.count(crossAxisCount: 7, crossAxisSpacing: 8, mainAxisSpacing: 8, children: dayWidgets))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _legend(const Color(0xFFE0F0FF), "Trống"),
              _legend(Colors.grey.shade300, "Không khả dụng"),
              _legend(Colors.orange.shade200, "Ngày lễ"),
              _legend(primary, "Đang chọn"),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _selectedDate == null
                  ? null
                  : () {
                if (isSelectMode) {
                  Navigator.pop(context, _selectedDate);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SelectTimeDoctorScreen(
                        profile: widget.profile,
                        specialty: widget.specialty,
                        selectedDate: _selectedDate!,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Tiếp tục", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String text) {
    return Row(children: [
      Container(width: 16, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 12)),
    ]);
  }
}
