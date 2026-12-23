import 'package:flutter/material.dart';

/// Аппын үндэс. Router болон provider-ууд 2 дахь өдөр энд холбогдоно.
class CargoApp extends StatelessWidget {
  const CargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Карго',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const _StartScreen(),
    );
  }
}

class _StartScreen extends StatelessWidget {
  const _StartScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карго')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_shipping_outlined, size: 72),
            SizedBox(height: 16),
            Text('Ачаа бүртгэл, хяналтын систем'),
          ],
        ),
      ),
    );
  }
}
