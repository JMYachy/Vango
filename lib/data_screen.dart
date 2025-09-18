import 'package:flutter/material.dart';

class DataScreen extends StatelessWidget {
  final String title;
  final int terminalId;
  final String route;

  const DataScreen({super.key, required this.title, required this.terminalId, required this.route});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          'Displaying $title for Terminal ID: $terminalId\nRoute: $route',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}