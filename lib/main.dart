import 'package:flutter/material.dart';

void main() {
  runApp(const HadirkuApp());
}

/// Brand tokens from design/DESIGN.md. Royal blue comes from the Hadirku logo.
abstract final class HadirkuColors {
  static const blue = Color(0xFF1A54E6);
  static const blueInk = Color(0xFF123FB0);
  static const blueSoft = Color(0xFFE6EDFD);
  static const ink = Color(0xFF0E1627);
  static const muted = Color(0xFF566174);
  static const mist = Color(0xFFF1F4F9);
  static const line = Color(0xFFDCE2EC);
  static const late = Color(0xFF9A4A00);
  static const error = Color(0xFFB4232B);
}

class HadirkuApp extends StatelessWidget {
  const HadirkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadirku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: HadirkuColors.blue,
          primary: HadirkuColors.blue,
          surface: Colors.white,
          error: HadirkuColors.error,
        ),
        scaffoldBackgroundColor: HadirkuColors.mist,
        fontFamily: 'Plus Jakarta Sans',
      ),
      home: const StartScreen(),
    );
  }
}

/// First screen until the screens in design/hadirku-mobile.figcraft are built.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Image.asset('assets/brand/hadirku.png', width: 52, height: 52),
              const SizedBox(height: 16),
              Text(
                'Hadirku',
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: HadirkuColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Layar aplikasi belum dibangun. Desainnya ada di design/hadirku-mobile.figcraft.',
                style: text.bodyMedium?.copyWith(color: HadirkuColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
