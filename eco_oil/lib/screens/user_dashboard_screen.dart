import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import 'academy_screen.dart';
import 'article_detail_screen.dart';
import 'drop_point_screen.dart';
import 'tukar_poin_screen.dart';
import 'pickup_request_screen.dart';
import 'order_screen.dart';
import '../services/api_service.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  Map<String, dynamic>? _userProfile;
  List<dynamic> _articles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final profile = await ApiService.getUserProfile();
      List<dynamic> articles = [];
      try {
        articles = await ApiService.getArticles();
      } catch (_) {}

      setState(() {
        _userProfile = profile;
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = _userProfile?['name'] ?? 'Guest';
    final userPoints = _userProfile?['points'] ?? 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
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
                      const Text(
                        'Selamat datang!',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textLight,
                        ),
                      ),
                      _isLoading 
                        ? const SizedBox(width: 100, height: 20, child: LinearProgressIndicator())
                        : Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.softShadow,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey[200],
                      child: const Icon(Icons.person_rounded, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Points Card
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppTheme.glowShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.stars_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Poin', style: TextStyle(color: Colors.white70, fontSize: 13), overflow: TextOverflow.ellipsis),
                                Text(
                                  _isLoading ? '...' : userPoints.toString(),
                                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 40, color: Colors.white54),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const TukarPoinScreen()));
                      },
                      child: const Column(
                        children: [
                          Icon(Icons.sync_alt, color: Colors.white),
                          SizedBox(height: 4),
                          Text('Tukar Poin', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderScreen()));
                      },
                      child: const Column(
                        children: [
                          Icon(Icons.history, color: Colors.white),
                          SizedBox(height: 4),
                          Text('Riwayat', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              
              // Menu Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMenuCard(
                      title: 'Pick-up',
                      icon: Icons.delivery_dining,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PickupRequestScreen())).then((_) => _fetchData());
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMenuCard(
                      title: 'Drop Point',
                      icon: Icons.store,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const DropPointScreen()));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              // Academy Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'EcoOil Academy',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AcademyScreen()));
                    },
                    child: const Text('Lihat Semua', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_articles.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(
                        builder: (context) => ArticleDetailScreen(
                          title: _articles[0]['title'],
                          author: _articles[0]['author'],
                          duration: _articles[0]['duration'],
                          content: _articles[0]['content'],
                        )
                      )
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.lightGreen,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.school, color: AppTheme.primaryGreen, size: 40),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _articles[0]['title'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _articles[0]['content'],
                                style: const TextStyle(fontSize: 11, color: AppTheme.textLight, height: 1.4),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Center(child: Text('Belum ada artikel terbaru.')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({required String title, required IconData icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.accentYellow.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppTheme.accentOrange),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
