// lib/screens/booking/select_time_doctor_screen.dart
import 'package:flutter/material.dart';
import '../../utils/data_utils.dart';
import '../../services/schedule_service.dart';
import 'confirm_booking_screen.dart';

class SelectTimeDoctorScreen extends StatefulWidget {
  final dynamic profile;
  final Map<String, dynamic> specialty;
  final DateTime selectedDate;

  const SelectTimeDoctorScreen({
    super.key,
    required this.profile,
    required this.specialty,
    required this.selectedDate,
  });

  @override
  State<SelectTimeDoctorScreen> createState() =>
      _SelectTimeDoctorScreenState();
}

class _SelectTimeDoctorScreenState extends State<SelectTimeDoctorScreen> {
  final Color primary = const Color(0xFF0077B6);

  List<Map<String, dynamic>> schedules = [];
  List<String> availableDates = [];

  bool loading = true;
  String? error;

  late DateTime currentSelectedDate;

  int selectedDoctorIndex = -1;
  int? selectedSlotId;

  bool get isSelectMode =>
      (ModalRoute.of(context)?.settings.arguments == "select");

  @override
  void initState() {
    super.initState();
    currentSelectedDate = widget.selectedDate;
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    try {
      final svc = ScheduleService();

      final depId = getInt(widget.specialty,
          ['DepartmentID', 'departmentID', 'id']) ??
          0;

      final dateStr =
          "${currentSelectedDate.year.toString().padLeft(4, '0')}-"
          "${currentSelectedDate.month.toString().padLeft(2, '0')}-"
          "${currentSelectedDate.day.toString().padLeft(2, '0')}";

      final response =
      await svc.fetchByDepartmentAndDate(depId, dateStr);

      setState(() {
        availableDates = List<String>.from(response["availableDates"] ??
            response["AvailableDates"] ??
            []);
        schedules = List<Map<String, dynamic>>.from(response["schedules"] ??
            response["Schedules"] ??
            []);
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = "Không thể tải lịch bác sĩ.\n$e";
        loading = false;
      });
    }
  }

  // --------------------------------------------
  // COMMON UI
  // --------------------------------------------
  Widget _stepProgress() {
    final steps = [
      {"icon": Icons.person, "label": "Hồ sơ"},
      {"icon": Icons.medical_services_outlined, "label": "Chuyên khoa"},
      {"icon": Icons.calendar_today, "label": "Ngày"},
      {"icon": Icons.access_time, "label": "Giờ"},
      {"icon": Icons.wallet, "label": "Thanh toán"},
    ];

    int currentStep = 4;

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            _stepIcon(
              steps[i]["icon"] as IconData,
              i < currentStep,
              const Color(0xFF0077B6),
              Colors.grey.shade400,
            ),
            if (i < steps.length - 1)
              Expanded(
                child: Container(height: 2, color: Colors.grey.shade300),
              )
          ]
        ],
      ),
    );
  }

  Widget _stepIcon(
      IconData icon, bool active, Color activeColor, Color inactiveColor) {
    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color:
        active ? activeColor.withOpacity(0.12) : inactiveColor.withOpacity(0.15),
        border: Border.all(color: active ? activeColor : inactiveColor, width: 2),
      ),
      child: Icon(icon, size: 18, color: active ? activeColor : inactiveColor),
    );
  }

  bool _isSaturday() => currentSelectedDate.weekday == DateTime.saturday;

  int _minutes(String hhmm) {
    try {
      final p = hhmm.split(':');
      return int.parse(p[0]) * 60 + int.parse(p[1]);
    } catch (_) {
      return 24 * 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        "${currentSelectedDate.day}/${currentSelectedDate.month}/${currentSelectedDate.year}";

    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Chọn khung giờ khám",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
          child: Text(error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red)))
          : Column(
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _stepProgress()),
          _header(formattedDate),
          const SizedBox(height: 8),
          _dateSelector(),
          const SizedBox(height: 8),
          Expanded(
            child: schedules.isEmpty
                ? const Center(
                child: Text("Không có bác sĩ khả dụng trong ngày.",
                    style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: schedules.length,
              itemBuilder: (_, i) =>
                  _doctorCard(schedules[i], i),
            ),
          ),
          if (_isSaturday())
            const Padding(
              padding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Thứ 7 bệnh viện làm từ 06:30 - 12:00.",
                style: TextStyle(
                    color: Colors.red,
                    fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(String date) {
    final specialtyName =
    getStr(widget.specialty, ['DepartmentName', 'departmentName', 'name']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      color: Colors.blue.shade50,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hồ sơ: ${getStr(widget.profile, ['FullName', 'fullName'])}",
                style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            const SizedBox(height: 4),
            Text("Chuyên khoa: $specialtyName",
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            Text("Ngày khám: $date",
                style: const TextStyle(fontSize: 14)),
          ]),
    );
  }

  Widget _dateSelector() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 12),
        itemCount: availableDates.length,
        itemBuilder: (_, i) {
          final dateStr = availableDates[i];
          final date = DateTime.parse(dateStr);
          final nowStr =
              "${currentSelectedDate.year.toString().padLeft(4, '0')}-${currentSelectedDate.month.toString().padLeft(2, '0')}-${currentSelectedDate.day.toString().padLeft(2, '0')}";
          final isSelected = dateStr == nowStr;

          return GestureDetector(
            onTap: () {
              setState(() {
                currentSelectedDate = date;
                selectedDoctorIndex = -1;
                selectedSlotId = null;
              });
              _loadSchedules();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                  color: isSelected ? primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary)),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("${date.day}/${date.month}",
                        style: TextStyle(
                            color:
                            isSelected ? Colors.white : primary,
                            fontWeight: FontWeight.bold)),
                    Text("${date.year}",
                        style: TextStyle(
                            color:
                            isSelected ? Colors.white : primary)),
                  ]),
            ),
          );
        },
      ),
    );
  }

  Widget _doctorCard(Map schedule, int index) {
    final doctorName = schedule['FullName'] ?? schedule['fullName'];
    final room = schedule['Room'] ?? schedule['room'] ?? "Không rõ";

    final rawSlots = List<Map<String, dynamic>>.from(
        schedule['TimeSlots'] ?? schedule['timeSlots'] ?? []);

    final bool isSat = _isSaturday();
    final filteredSlots = isSat
        ? rawSlots.where((s) {
      final end = (s['EndTime'] ?? s['endTime'] ?? '');
      return _minutes(end) <= (12 * 60);
    }).toList()
        : rawSlots;

    final expanded = selectedDoctorIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: expanded ? primary : Colors.grey.shade300),
      ),
      child: ExpansionTile(
        initiallyExpanded: expanded,
        onExpansionChanged: (o) {
          setState(() {
            selectedDoctorIndex = o ? index : -1;
            selectedSlotId = null;
          });
        },
        leading: CircleAvatar(
            backgroundColor: primary.withOpacity(0.1),
            child: const Icon(Icons.person, color: Color(0xFF0077B6))),
        title: Text(doctorName,
            style:
            TextStyle(fontWeight: FontWeight.bold, color: primary, fontSize: 16)),
        subtitle: Text(room, style: const TextStyle(color: Colors.grey)),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text("Khung giờ khả dụng:",
                style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: filteredSlots.isEmpty
                ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text("Không có khung giờ khả dụng."),
                ))
                : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredSlots.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.6),
                itemBuilder: (_, i) {
                  final slot = filteredSlots[i];
                  final slotId =
                      slot["TimeSlotID"] ?? slot["timeSlotId"];
                  final start = slot['StartTime'] ?? slot['startTime'];
                  final end = slot['EndTime'] ?? slot['endTime'];
                  final timeRange = "$start - $end";
                  final isSelected = selectedSlotId == slotId;

                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedSlotId = slotId);
                      _handleSlotSelected(schedule, slot, timeRange);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? primary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isSelected ? primary : Colors.grey),
                      ),
                      child: Center(
                        child: Text(timeRange,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color:
                                isSelected ? Colors.white : primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                    ),
                  );
                }),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // --------------------------------------------
  // RETURN DATA
  // --------------------------------------------
  void _handleSlotSelected(
      Map schedule, Map slot, String timeRange) {
    final doctorData = {
      "doctorId": schedule["DoctorID"] ?? schedule["doctorId"],
      "name": schedule["FullName"] ?? schedule["fullName"],
      "room": schedule["Room"] ?? schedule["room"],
      "scheduleId": schedule["ScheduleID"] ?? schedule["scheduleId"],
      "timeSlotId": slot["TimeSlotID"] ?? slot["timeSlotId"],
    };

    final dateString =
        "${currentSelectedDate.year.toString().padLeft(4, '0')}-"
        "${currentSelectedDate.month.toString().padLeft(2, '0')}-"
        "${currentSelectedDate.day.toString().padLeft(2, '0')}";

    final result = {
      "specialty": widget.specialty,
      "date": currentSelectedDate,
      "dateString": dateString,
      "time": timeRange,
      "doctor": doctorData,
      "scheduleId": doctorData["scheduleId"],
      "timeSlotId": doctorData["timeSlotId"],
    };

    // SELECT MODE -> trả ngược về ConfirmBooking
    if (isSelectMode) {
      Navigator.pop(context, result);
      return;
    }

    // CHỌN 1 MỚI -> đi tới ConfirmBookingScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmBookingScreen(
          profile: widget.profile,
          initialSpecialty: widget.specialty,
          initialDate: currentSelectedDate,
          initialTime: timeRange,
          initialDoctor: doctorData,
        ),
      ),
    );
  }
}
