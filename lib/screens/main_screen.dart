import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'personal_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardScreen(),
      const Center(
        child: Text(
          'Chưa có thông báo nào 🩺',
          style: TextStyle(fontSize: 16),
        ),
      ),
      const PersonalScreen(),
    ];
  }

  // final List<String> _titles = const [
  //   'Trang chủ',
  //   'Thông báo',
  //   'Cá nhân',
  // ];

  void _onItemTapped(int index) {
    if (index != _selectedIndex) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFF2FBFC),
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   elevation: 1.2,
      //   centerTitle: true,
      //   title: Text(
      //     _titles[_selectedIndex],
      //     style: const TextStyle(
      //       color: primary,
      //       fontWeight: FontWeight.bold,
      //       fontSize: 20,
      //     ),
      //   ),
      // ),

      // Giữ trạng thái tab bằng IndexedStack
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),

      bottomNavigationBar: _buildBottomNavBar(primary),
    );
  }

  Widget _buildBottomNavBar(Color primary) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: primary,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none),
              activeIcon: Icon(Icons.notifications),
              label: 'Thông báo',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Cá nhân',
            ),
          ],
        ),
      ),
    );
  }
}
