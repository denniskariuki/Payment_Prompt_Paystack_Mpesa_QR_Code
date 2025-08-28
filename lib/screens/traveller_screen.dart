import 'package:flutter/material.dart';

class TravellerScreen extends StatelessWidget {
  const TravellerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Traveller")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.phone_android, size: 80, color: Colors.green),
            SizedBox(height: 20),
            Text(
              "When the cashier requests payment,\n"
                  "you will receive an M-Pesa prompt.\n"
                  "Enter your PIN to complete the payment.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
