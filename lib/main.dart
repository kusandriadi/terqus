import 'package:flutter/material.dart';

import 'screens/hosts_screen.dart';

void main() {
  runApp(const TerqusApp());
}

class TerqusApp extends StatelessWidget {
  const TerqusApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'terqus',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD97757),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF14110F),
      ),
      home: const HostsScreen(),
    );
  }
}
