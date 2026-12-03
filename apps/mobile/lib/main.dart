import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_mobile/app/bootstrap.dart';

void main() {
  runApp(
    const ProviderScope(
      child: KuralviMobileApp(),
    ),
  );
}
