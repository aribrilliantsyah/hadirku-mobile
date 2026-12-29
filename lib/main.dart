import 'package:flutter/material.dart';
import 'screens/dashboard_shell.dart';
import 'theme/hadirku_theme.dart';

export 'theme/hadirku_theme.dart' show HadirkuColors;

void main() {
  runApp(const HadirkuApp());
}

class HadirkuApp extends StatelessWidget {
  const HadirkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadirku',
      debugShowCheckedModeBanner: false,
      theme: buildHadirkuTheme(),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: const TextScaler.linear(0.92),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const DashboardShell(),
    );
  }
}
