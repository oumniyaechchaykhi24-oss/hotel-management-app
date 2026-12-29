import 'package:flutter/material.dart';
import 'presentation/router.dart';
import 'presentation/theme/app_theme.dart';  

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Réservation Hôtel',
      theme: AppTheme.dark, 
      routerConfig: router,
    );
  }
}