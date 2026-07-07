import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/main_layout.dart';

void main() {
  runApp(const EcoOilApp());
}

class EcoOilApp extends StatelessWidget {
  const EcoOilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoOil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/user_dashboard': (context) => const MainLayout(role: UserRole.user),
        '/pengepul_dashboard': (context) => const MainLayout(role: UserRole.pengepul),
        '/admin_dashboard': (context) => const MainLayout(role: UserRole.admin),
      },
    );
  }
}
