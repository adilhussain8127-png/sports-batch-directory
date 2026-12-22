import 'package:flutter/material.dart';

import 'screens/batch_list_screen.dart';

void main() {
  runApp(const SportsBatchApp());
}

class SportsBatchApp extends StatelessWidget {
  const SportsBatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sports Batch Directory',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const BatchListScreen(),
    );
  }
}
