import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class AdminValidateTransactionsScreen extends StatefulWidget {
  const AdminValidateTransactionsScreen({super.key});

  @override
  State<AdminValidateTransactionsScreen> createState() => _AdminValidateTransactionsScreenState();
}

class _AdminValidateTransactionsScreenState extends State<AdminValidateTransactionsScreen> {
  List<dynamic> _pickups = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPickups();
  }

  Future<void> _fetchPickups() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final pickups = await ApiService.getPickups();
      setState(() {
        _pickups = pickups;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    try {
      await ApiService.updatePickupStatus(id, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status berhasil diubah menjadi $status')),
      );
      _fetchPickups();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Validasi Transaksi', style: TextStyle(color: AppTheme.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textDark),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey[200], height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _fetchPickups,
                  child: _pickups.isEmpty
                      ? const Center(child: Text('Belum ada transaksi', style: TextStyle(color: AppTheme.textDark)))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _pickups.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final pickup = _pickups[index];
                            final status = pickup['status'];
                            final isPendingOrAccepted = status == 'pending' || status == 'accepted';
                            final points = (double.parse(pickup['volume_liters'].toString()) * 20).toInt();

                            Color statusColor = AppTheme.textLight;
                            Color statusBgColor = Colors.grey.shade200;
                            String statusText = status.toString().toUpperCase();

                            if (status == 'pending') {
                              statusColor = AppTheme.accentOrange;
                              statusBgColor = AppTheme.accentYellow.withValues(alpha: 0.2);
                            } else if (status == 'accepted') {
                              statusColor = Colors.blue;
                              statusBgColor = Colors.blue.withValues(alpha: 0.2);
                            } else if (status == 'completed') {
                              statusColor = AppTheme.primaryGreen;
                              statusBgColor = AppTheme.lightGreen;
                            } else if (status == 'rejected') {
                              statusColor = Colors.red;
                              statusBgColor = Colors.red.withValues(alpha: 0.2);
                            }

                            return Container(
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
                                        'REQ-${pickup['id']}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusBgColor,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(Icons.person, size: 16, color: Colors.grey),
                                      const SizedBox(width: 8),
                                      Text('User ID: ${pickup['user_id']}', style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
                                    ],
                                  ),
                                  if (pickup['pengepul_id'] != null) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.storefront, size: 16, color: Colors.grey),
                                        const SizedBox(width: 8),
                                        Text('Pengepul ID: ${pickup['pengepul_id']}', style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.local_drink, size: 16, color: Colors.grey),
                                      const SizedBox(width: 8),
                                      Text('Volume: ${pickup['volume_liters']} Liter = $points Poin', style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
                                    ],
                                  ),
                                  if (isPendingOrAccepted) ...[
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => _updateStatus(pickup['id'].toString(), 'rejected'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.red,
                                              side: const BorderSide(color: Colors.red),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: const Text('Tolak'),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => _updateStatus(pickup['id'].toString(), 'completed'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppTheme.primaryGreen,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: const Text('Selesaikan'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
