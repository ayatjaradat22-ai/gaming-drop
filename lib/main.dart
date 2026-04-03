import 'package:flutter/material.dart';
import 'gaming.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برا السالفة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A0CA3)),
        useMaterial3: true,
      ),
      home: BraAlSalfaGame(),
    );
  }
}
