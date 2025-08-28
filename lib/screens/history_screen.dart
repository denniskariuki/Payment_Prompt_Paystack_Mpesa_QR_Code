import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment History")),
      body: ListView.builder(
        itemCount: 5, // Example data
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: Text("Payment ${index + 1} - Ksh ${(index + 1) * 100}"),
            subtitle: const Text("Status: Success"),
            trailing: const Icon(Icons.check_circle, color: Colors.green),
          );
        },
      ),
    );
  }
}