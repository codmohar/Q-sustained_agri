// ============================================================
// QBCRP Mobile Application - Main Entry Point
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/router.dart';
import 'core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0D1B2E),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const QBCRPApp());
}

class QBCRPApp extends StatelessWidget {
  const QBCRPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'QBCRP — Quantum Bio-Climate Resilience',
      debugShowCheckedModeBanner: false,
      theme: buildQTheme(),
      routerConfig: appRouter,
    );
  }
}
