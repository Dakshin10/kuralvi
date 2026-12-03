import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

void main() {
  runApp(const KuralviDashboardWebApp());
}

class KuralviDashboardWebApp extends StatelessWidget {
  const KuralviDashboardWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuralvi Dashboard',
      theme: KuralviTheme.light(isLeaderOrWeb: true),
      locale: const Locale('ta'),
      supportedLocales: KuralviLocalizations.supportedLocales,
      localizationsDelegates: const [
        KuralviLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Scaffold(
        body: Center(
          child: Text('Kuralvi Web Dashboard — Placeholder'),
        ),
      ),
    );
  }
}
