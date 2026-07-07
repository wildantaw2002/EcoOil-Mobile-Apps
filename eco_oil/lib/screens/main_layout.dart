import 'package:flutter/material.dart';
import 'user_dashboard_screen.dart';
import 'pengepul_dashboard_screen.dart';
import 'admin_dashboard_screen.dart';
import 'order_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import '../theme/app_theme.dart';

enum UserRole { user, pengepul, admin }

class MainLayout extends StatefulWidget {
  final UserRole role;
  const MainLayout({super.key, this.role = UserRole.user});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  late final List<Widget> _pages;
  late final List<BottomNavigationBarItem> _navItems;

  @override
  void initState() {
    super.initState();
    
    if (widget.role == UserRole.admin) {
      _pages = [
        const AdminDashboardScreen(),
        const NotificationScreen(),
        ProfileScreen(role: widget.role),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded), label: 'Notifikasi'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
      ];
    } else {
      _pages = [
        widget.role == UserRole.pengepul ? const PengepulDashboardScreen() : const UserDashboardScreen(),
        const OrderScreen(),
        const NotificationScreen(),
        ProfileScreen(role: widget.role),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Order'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded), label: 'Notifikasi'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
      ];
    }
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primaryGreen,
          unselectedItemColor: Colors.grey[400],
          showUnselectedLabels: true,
          elevation: 0,
          items: _navItems,
        ),
      ),
    );
  }
}
