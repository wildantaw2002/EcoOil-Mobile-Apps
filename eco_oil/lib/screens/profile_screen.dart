import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import 'main_layout.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  final UserRole role; // Kept for fallback, but we'll prioritize API data
  const ProfileScreen({super.key, this.role = UserRole.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userProfile;
  List<dynamic> _pickups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final profile = await ApiService.getUserProfile();
      final pickups = await ApiService.getPickups();
      
      setState(() {
        _userProfile = profile;
        _pickups = pickups;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine Role
    String roleStr = _userProfile?['role'] ?? widget.role.name;
    bool isAdmin = roleStr == 'admin';
    bool isPengepul = roleStr == 'pengepul';
    
    // Determine Display Name
    String displayName = _userProfile?['name'] ?? 'Loading...';
    
    // Determine Subtitle
    String subtitle = '';
    if (isAdmin) subtitle = 'Administrator Sistem';
    else if (isPengepul) subtitle = 'Mitra Pengepul Resmi';
    else subtitle = 'Eco Hero Member';

    // Calculate Stats
    double totalVolume = 0.0;
    int totalPoints = _userProfile?['points'] ?? 0;
    
    // Filter completed pickups for user or pengepul
    final completedPickups = _pickups.where((p) => p['status'] == 'completed').toList();
    if (isPengepul) {
      // Pengepul might see all pending + their completed. Filter only theirs
      final myPickups = completedPickups.where((p) => p['pengepul_id'] == _userProfile?['id']);
      for (var p in myPickups) {
        totalVolume += double.tryParse(p['volume_liters'].toString()) ?? 0.0;
      }
    } else {
      for (var p in completedPickups) {
        totalVolume += double.tryParse(p['volume_liters'].toString()) ?? 0.0;
      }
    }
    
    // Assuming 1 Liter prevents ~0.8 Kg CO2 (Example metric)
    double emisiDicegah = totalVolume * 0.8;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 100), // Adjusted for transparent app bar
            // Avatar & Name
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[300],
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: _isLoading 
                        ? const CircularProgressIndicator()
                        : const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            // Statistics Container (Hide for Admin)
            if (!isAdmin)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppTheme.softShadow,
                ),
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      children: [
                        _buildStatItem(isPengepul ? 'Total Dijemput' : 'Total Setor', totalVolume.toStringAsFixed(1), 'Liter'),
                        Container(width: 1, height: 40, color: Colors.grey[200]),
                        _buildStatItem('Poin', totalPoints.toString(), 'Coin'),
                        Container(width: 1, height: 40, color: Colors.grey[200]),
                        _buildStatItem('Emisi Dicegah', emisiDicegah.toStringAsFixed(1), 'Kg CO2'),
                      ],
                    ),
              ),
            if (!isAdmin) const SizedBox(height: 30),
            
            // Settings Menu
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                children: [
                  _buildMenuItem(Icons.person_outline, 'Edit Profil'),
                  const Divider(height: 1, indent: 60),
                  _buildMenuItem(Icons.security, 'Keamanan & Kata Sandi'),
                  const Divider(height: 1, indent: 60),
                  _buildMenuItem(Icons.help_outline, 'Pusat Bantuan'),
                  const Divider(height: 1, indent: 60),
                  _buildMenuItem(Icons.logout, 'Keluar', isLogout: true, context: context),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBlue),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isLogout = false, BuildContext? context}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isLogout ? Colors.red.withOpacity(0.1) : AppTheme.lightGreen,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isLogout ? Colors.red : AppTheme.primaryGreen),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isLogout ? Colors.red : AppTheme.textDark,
        ),
      ),
      trailing: isLogout ? null : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () async {
        if (isLogout && context != null) {
          await ApiService.logout();
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, '/auth');
        }
      },
    );
  }
}
