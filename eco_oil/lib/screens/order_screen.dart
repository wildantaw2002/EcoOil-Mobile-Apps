import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import '../utils/whatsapp_service.dart';
import '../services/api_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List<dynamic> _pickups = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final pickups = await ApiService.getPickups();
      setState(() {
        _pickups = pickups;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Riwayat Order'),
          backgroundColor: Colors.transparent,
          bottom: const TabBar(
            labelColor: AppTheme.primaryGreen,
            unselectedLabelColor: AppTheme.textLight,
            indicatorColor: AppTheme.primaryGreen,
            tabs: [
              Tab(text: 'Dalam Proses'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        extendBodyBehindAppBar: true,
        body: GradientBackground(
          child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
              : TabBarView(
                  children: [
                    _buildOrderList(isCompleted: false),
                    _buildOrderList(isCompleted: true),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildOrderList({required bool isCompleted}) {
    final filteredPickups = _pickups.where((p) {
      final status = p['status'];
      if (isCompleted) {
        return status == 'completed' || status == 'rejected';
      } else {
        return status == 'pending' || status == 'accepted';
      }
    }).toList();

    if (filteredPickups.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchOrders,
        child: ListView(
          children: const [
            SizedBox(height: 150),
            Center(child: Text('Belum ada data', style: TextStyle(color: AppTheme.textDark))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchOrders,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
        itemCount: filteredPickups.length,
        itemBuilder: (context, index) {
          final order = filteredPickups[index];
          final status = order['status'];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppTheme.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #REQ-${order['id']}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isCompleted ? AppTheme.lightGreen : AppTheme.accentYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status.toString().toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? AppTheme.primaryGreen : AppTheme.accentOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.water_drop, color: AppTheme.accentOrange),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Minyak Jelantah', style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('${order['volume_liters']} Liter • Estimasi +${(double.parse(order['volume_liters'].toString()) * 20).toInt()} Poin', style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order['pickup_date'] ?? '', style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
                    if (!isCompleted && status == 'accepted')
                      TextButton.icon(
                        onPressed: () async {
                          final invoice = 'REQ-${order['id']}';
                          try {
                            await WhatsAppService.launchWhatsApp(
                              'Halo Pengepul EcoOil, saya ingin menanyakan status penjemputan untuk order saya dengan nomor $invoice.'
                            );
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.chat, size: 16, color: AppTheme.primaryGreen),
                        label: const Text('Hubungi Pengepul', style: TextStyle(fontSize: 12, color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          backgroundColor: AppTheme.lightGreen,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
