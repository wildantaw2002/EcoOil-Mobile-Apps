import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import 'pengepul_pickup_list_screen.dart';
import 'order_screen.dart';
import '../services/api_service.dart';

class PengepulDashboardScreen extends StatefulWidget {
  const PengepulDashboardScreen({super.key});

  @override
  State<PengepulDashboardScreen> createState() => _PengepulDashboardScreenState();
}

class _PengepulDashboardScreenState extends State<PengepulDashboardScreen> {
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final profile = await ApiService.getUserProfile();
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportData() async {
    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mempersiapkan export data...')),
      );

      final pickups = await ApiService.getPickups();
      
      List<List<dynamic>> rows = [
        ['ID', 'User ID', 'Volume (Liters)', 'Alamat', 'Status', 'Tanggal Pick-up', 'Catatan']
      ];
      
      for (var pickup in pickups) {
        rows.add([
          pickup['id'] ?? '',
          pickup['user_id'] ?? '',
          pickup['volume_liters'] ?? '',
          pickup['address'] ?? '',
          pickup['status'] ?? '',
          pickup['pickup_date'] ?? '',
          pickup['notes'] ?? ''
        ]);
      }
      
      String csv = const ListToCsvConverter().convert(rows);
      
      Directory? directory = await getDownloadsDirectory();
      directory ??= await getApplicationDocumentsDirectory();
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${directory.path}/Laporan_Penjemputan_$timestamp.csv';
      final file = File(path);
      await file.writeAsString(csv);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data berhasil diexport ke:\n$path'),
            backgroundColor: AppTheme.primaryGreen,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = _userProfile?['name'] ?? 'Pengepul';
    final userPoints = _userProfile?['points'] ?? 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 60.0, left: 24.0, right: 24.0, bottom: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, Selamat datang! 👋',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textDark.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _isLoading 
                        ? const SizedBox(width: 120, height: 24, child: LinearProgressIndicator(borderRadius: BorderRadius.all(Radius.circular(4))))
                        : Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                              letterSpacing: -0.5,
                            ),
                          ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.primaryGreen,
                      child: Icon(Icons.person_outline_rounded, color: Colors.white, size: 30),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Balance Card (Glassmorphism/Premium)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)], // Darker premium green
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B5E20).withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Stack(
                  children: [
                    // Decorative circle top right
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    // Decorative circle bottom left
                    Positioned(
                      bottom: -40,
                      left: -20,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.monetization_on_rounded, color: AppTheme.accentYellow, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Total Saldo Poin',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _isLoading
                                    ? Container(width: 100, height: 30, color: Colors.white24)
                                    : Text(
                                        userPoints.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                              ],
                            ),
                          ),
                          Container(width: 1.5, height: 50, color: Colors.white.withValues(alpha: 0.3)),
                          const SizedBox(width: 20),
                          // Actions
                          GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderScreen()));
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.history_rounded, color: Colors.white, size: 24),
                                ),
                                const SizedBox(height: 8),
                                const Text('Riwayat', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              const Text(
                'Menu Pengepul',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 16),
              
              // Menu Grid
              Row(
                children: [
                  Expanded(
                    child: _buildModernMenuCard(
                      title: 'List Penjemputan',
                      subtitle: 'Request baru',
                      iconData: Icons.local_shipping_rounded,
                      color: AppTheme.primaryGreen,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PengepulPickupListScreen())).then((_) => _fetchProfile());
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildModernMenuCard(
                      title: 'Market Place',
                      subtitle: 'Beli & Jual',
                      iconData: Icons.storefront_rounded,
                      color: AppTheme.accentOrange,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildModernMenuCard(
                title: 'Export Database',
                subtitle: 'Unduh laporan data penjemputan',
                iconData: Icons.data_usage_rounded,
                color: Colors.blueAccent,
                isFullWidth: true,
                onTap: _exportData,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernMenuCard({
    required String title,
    required String subtitle,
    required IconData iconData,
    required Color color,
    bool isFullWidth = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
          border: Border.all(color: color.withValues(alpha: 0.1), width: 1.5),
        ),
        child: isFullWidth 
          ? Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(iconData, color: color, size: 32),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.5), size: 16),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(iconData, color: color, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                ),
              ],
            ),
      ),
    );
  }
}
