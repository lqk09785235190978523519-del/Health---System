import 'package:flutter/material.dart';

class StepProgressBar extends StatelessWidget {
  final int currentStep; // 1–6

  const StepProgressBar({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = [
      Icons.person,
      Icons.medical_information_outlined,
      Icons.list_alt_rounded,
      Icons.access_time,
      Icons.wallet,
      Icons.receipt_long,
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(steps.length * 2 - 1, (i) {
            if (i.isOdd) return _stepLine();

            final stepIndex = i ~/ 2;
            final isActive = (stepIndex + 1) <= currentStep;

            return _stepIcon(steps[stepIndex], isActive);
          }),
        ),
      ],
    );
  }

  Widget _stepIcon(IconData icon, bool active) {
    final Color activeColor = const Color(0xFF0077B6);
    final Color inactiveColor = const Color(0xFFE0E0E0);

    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(12),
        color: active ? activeColor.withOpacity(0.1) : inactiveColor.withOpacity(0.3),
        border: Border.all(
          color: active ? activeColor : Colors.grey.shade400,
          width: 2,
        ),
      ),
      child: Icon(icon, size: 18, color: active ? activeColor : Colors.grey),
    );
  }

  Widget _stepLine() {
    return Expanded(
      child: Container(
        height: 2,
        color: Colors.grey.shade300,
        margin: const EdgeInsets.symmetric(horizontal: 2),
      ),
    );
  }
}
