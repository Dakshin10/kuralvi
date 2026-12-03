import 'package:flutter/material.dart';

void main() {
  runApp(const KuralviMobileApp());
}

class KuralviMobileApp extends StatelessWidget {
  const KuralviMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuralvi (குரல்வி)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B4EFF)),
        useMaterial3: true,
      ),
      home: const S01LanguagePlaceholder(),
    );
  }
}

/// Placeholder for S01 — Language selection screen (M0).
class S01LanguagePlaceholder extends StatelessWidget {
  const S01LanguagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kuralvi · குரல்வி')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'குரல்வி — மொழியைத் தேர்ந்தெடுக்கவும்',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'S01 — Language (Placeholder)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
