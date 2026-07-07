import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import '../utils/whatsapp_service.dart';

class DropPointScreen extends StatelessWidget {
  const DropPointScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Data dummy untuk lokasi drop point
    final List<Map<String, dynamic>> dropPoints = [
      {
        'name': 'Bank Sampah EcoOil Pusat',
        'address': 'Jl. Melati No. 10, Jakarta Selatan',
        'distance': '1.2 km',
        'status': 'Tersedia', // Tersedia, Penuh, Tutup
      },
      {
        'name': 'Koperasi Hijau Daun',
        'address': 'Jl. Kebon Jeruk Raya No. 45, Jakarta Barat',
        'distance': '3.5 km',
        'status': 'Penuh',
      },
      {
        'name': 'Pengepul Berkah Jaya',
        'address': 'Jl. Sudirman Kav 21, Jakarta Pusat',
        'distance': '5.0 km',
        'status': 'Tutup',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Lokasi Drop Point', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
          itemCount: dropPoints.length,
          itemBuilder: (context, index) {
            final dp = dropPoints[index];
            final status = dp['status'] as String;
            
            Color statusColor;
            IconData statusIcon;
            
            if (status == 'Tersedia') {
              statusColor = AppTheme.primaryGreen;
              statusIcon = Icons.check_circle;
            } else if (status == 'Penuh') {
              statusColor = AppTheme.accentOrange;
              statusIcon = Icons.warning;
            } else {
              statusColor = Colors.grey;
              statusIcon = Icons.remove_circle;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          dp['name'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: statusColor),
                            const SizedBox(width: 4),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, size: 18, color: AppTheme.textLight),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dp['address'],
                          style: const TextStyle(fontSize: 13, color: AppTheme.textLight, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.directions_walk, size: 18, color: AppTheme.textLight),
                      const SizedBox(width: 8),
                      Text(
                        dp['distance'],
                        style: const TextStyle(fontSize: 13, color: AppTheme.textLight, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: status == 'Tutup' ? null : () async {
                        try {
                          await WhatsAppService.launchWhatsApp(
                            'Halo ${dp['name']}, saya ingin menyetorkan minyak jelantah ke lokasi Anda. Apakah saat ini masih bisa menerima?'
                          );
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('Hubungi via WhatsApp'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryGreen,
                        side: BorderSide(color: status == 'Tutup' ? Colors.grey.shade300 : AppTheme.primaryGreen),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
