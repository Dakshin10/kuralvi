import 'package:flutter/material.dart';

void main() {
  runApp(const KuralviDashboardWebApp());
}

class KuralviDashboardWebApp extends StatelessWidget {
  const KuralviDashboardWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuralvi Dashboard',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B4EFF)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Kuralvi Web Dashboard — Placeholder'),
        ),
      ),
    );
  }
}
