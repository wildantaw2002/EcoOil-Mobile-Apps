import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final notifs = await ApiService.getNotifications();
      setState(() {
        _notifications = notifs;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead(String id) async {
    try {
      await ApiService.markNotificationAsRead(id);
      _fetchNotifications();
    } catch (e) {
      debugPrint('Error marking as read: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    for (var notif in _notifications) {
      if (notif['is_read'] == 0 || notif['is_read'] == false) {
        await _markAsRead(notif['id'].toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text('Tandai Semua Dibaca', style: TextStyle(color: AppTheme.primaryGreen, fontSize: 12)),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty 
            ? const Center(child: Text('Belum ada notifikasi', style: TextStyle(color: AppTheme.textDark)))
            : RefreshIndicator(
                onRefresh: _fetchNotifications,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
                  itemCount: _notifications.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final notif = _notifications[index];
                    final isUnread = notif['is_read'] == 0 || notif['is_read'] == false;
                    final type = notif['type'] ?? 'info';
                    
                    IconData iconData = Icons.notifications;
                    Color iconColor = AppTheme.primaryGreen;
                    Color bgColor = AppTheme.lightGreen;

                    if (type == 'pickup') {
                      iconData = Icons.local_shipping;
                      iconColor = AppTheme.accentOrange;
                      bgColor = AppTheme.accentYellow.withValues(alpha: 0.2);
                    } else if (type == 'points') {
                      iconData = Icons.stars_rounded;
                    } else if (type == 'article') {
                      iconData = Icons.article;
                      iconColor = Colors.blue;
                      bgColor = Colors.blue.withValues(alpha: 0.2);
                    }

                    return GestureDetector(
                      onTap: () {
                        if (isUnread) {
                          _markAsRead(notif['id'].toString());
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isUnread ? Colors.white : Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: isUnread ? AppTheme.softShadow : [],
                          border: isUnread ? Border.all(color: AppTheme.lightGreen, width: 1.5) : null,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: bgColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(iconData, color: iconColor, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif['title'] ?? '',
                                          style: TextStyle(
                                            fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                            color: AppTheme.textDark,
                                          ),
                                        ),
                                      ),
                                      if (isUnread)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.redAccent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    notif['message'] ?? '',
                                    style: const TextStyle(fontSize: 13, color: AppTheme.textLight, height: 1.4),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _formatDate(notif['created_at']),
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString).toLocal();
      return DateFormat('dd MMM yyyy, HH:mm').format(date);
    } catch (e) {
      return '';
    }
  }
}
