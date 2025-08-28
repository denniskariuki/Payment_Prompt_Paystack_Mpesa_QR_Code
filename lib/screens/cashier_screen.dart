import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';

class CashierScreen extends StatefulWidget {
  final bool isHolidayRateActive;
  final VoidCallback? onMenuPressed;

  const CashierScreen({super.key, required this.isHolidayRateActive, this.onMenuPressed});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  String? generatedPaymentLink;
  bool showQrCode = false;
  bool isCustomAmount = false;
  bool isSendingStk = false;
  PaymentMethod selectedPaymentMethod = PaymentMethod.mpesa;

  // PayStack Configuration (In production, these should be stored securely)
  static const String paystackTestPublicKey = "pk_test_1d5eb3a9f0a3e5dee904621b949435439a37ef10";
  static const String paystackTestSecretKey = "sk_test_301177cc24245ee4396158eb8bbd672bec42bd38";

  // --- Rate Settings ---
  static const double _standardRate = 1000.0;
  static const double _holidayRate = 1500.0;
  double _currentRate = _standardRate;

  @override
  void initState() {
    super.initState();
    _currentRate = widget.isHolidayRateActive ? _holidayRate : _standardRate;
    amountController.text = _currentRate.toStringAsFixed(2);
  }

  @override
  void didUpdateWidget(CashierScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isHolidayRateActive != widget.isHolidayRateActive && !isCustomAmount) {
      setState(() {
        _currentRate = widget.isHolidayRateActive ? _holidayRate : _standardRate;
        amountController.text = _currentRate.toStringAsFixed(2);
      });
    }
  }

  Future<void> _sendStkPush() async {
    final phone = phoneController.text.trim();
    final amount = amountController.text.trim();

    if (phone.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Please enter both phone and amount"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isSendingStk = true;
    });

    try {
      // Call your Flask backend STK push endpoint
      final response = await http.post(
        Uri.parse("https://46f31f9c3e12.ngrok-free.app:5000/mpesa/stkpush"), // Updated to correct endpoint
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "phone": phone, // Send raw phone number, backend will format it
          "amount": amount,
        }),
      );

      setState(() {
        isSendingStk = false;
      });

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ M-Pesa STK Push sent successfully"),
              backgroundColor: Colors.green,
            ),
          );
          phoneController.clear();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("❌ Failed: ${responseData['message']}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Server error: ${response.statusCode} - ${response.body}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        isSendingStk = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Network error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _processPaystackPayment() async {
    final phone = phoneController.text.trim();
    final amount = amountController.text.trim();

    if (phone.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Please enter both phone and amount"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const LoadingDialog(),
    );

    try {
      // This would call your backend which integrates with PayStack's API
      final response = await http.post(
        Uri.parse("https://your-backend.com/paystack-payment"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phone": phone,
          "amount": amount,
          "email": "customer@example.com", // You would collect this in a real app
          "publicKey": paystackTestPublicKey,
        }),
      );

      Navigator.of(context).pop(); // Close loader

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ PayStack payment initiated successfully"),
              backgroundColor: Colors.green,
            ),
          );
          phoneController.clear();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("❌ Failed: ${responseData['message']}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Server error: ${response.statusCode}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.of(context).pop(); // Close loader
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Network error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generatePaymentQRCode() async {
    final phone = phoneController.text.trim();
    final amount = amountController.text.trim();

    if (phone.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Please enter both phone and amount"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const LoadingDialog(),
    );

    try {
      // Generate a payment link that will automatically trigger the selected payment method
      // In a real app, this would call your backend
      await Future.delayed(const Duration(seconds: 2));

      Navigator.of(context).pop(); // Close loader

      // Generate a payment link that includes the payment method parameter
      String paymentMethodParam = selectedPaymentMethod == PaymentMethod.mpesa ? "mpesa" : "paystack";
      setState(() {
        generatedPaymentLink = "https://your-payment-portal.com/pay?amount=$amount&phone=$phone&method=$paymentMethodParam";
        showQrCode = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ ${selectedPaymentMethod == PaymentMethod.mpesa ? 'M-Pesa' : 'PayStack'} QR code generated"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loader
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error generating QR code: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _toggleCustomAmount() {
    setState(() {
      isCustomAmount = !isCustomAmount;
      if (!isCustomAmount) {
        // Revert to the appropriate rate
        _currentRate = widget.isHolidayRateActive ? _holidayRate : _standardRate;
        amountController.text = _currentRate.toStringAsFixed(2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "Cashier Dashboard",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        actions: [
          if (widget.onMenuPressed != null)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.more_vert,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                onPressed: widget.onMenuPressed,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Subtitle
            const Text(
              "Manage payments and generate QR codes for travelers",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 40),

            // Phone Input
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Traveler Phone",
                  hintText: "07XX XXX XXX",
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone, color: Colors.grey),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Amount Input with Toggle
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    enabled: isCustomAmount,
                    decoration: InputDecoration(
                      labelText: "Amount (Ksh)",
                      labelStyle: TextStyle(color: Colors.grey[600]),
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.attach_money, color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isCustomAmount ? Icons.lock_open : Icons.lock_outline,
                          color: isCustomAmount ? Colors.green : Colors.grey,
                        ),
                        onPressed: _toggleCustomAmount,
                      ),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        isCustomAmount ? "Custom amount enabled" : "Tap lock to customize",
                        style: TextStyle(
                          fontSize: 12,
                          color: isCustomAmount ? Colors.green : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Rate Status Indicator
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.isHolidayRateActive
                    ? Colors.green.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.isHolidayRateActive
                      ? Colors.green
                      : Colors.blue,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.isHolidayRateActive
                        ? Icons.event_available
                        : Icons.event_note,
                    color: widget.isHolidayRateActive
                        ? Colors.green
                        : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.isHolidayRateActive
                        ? "Holiday Rate Active (Ksh $_holidayRate)"
                        : "Standard Rate Active (Ksh $_standardRate)",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.isHolidayRateActive
                          ? Colors.green
                          : Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method Selection
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Select Payment Method:",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text("M-Pesa"),
                          selected: selectedPaymentMethod == PaymentMethod.mpesa,
                          onSelected: (selected) {
                            setState(() {
                              selectedPaymentMethod = PaymentMethod.mpesa;
                            });
                          },
                          selectedColor: Colors.green,
                          labelStyle: TextStyle(
                            color: selectedPaymentMethod == PaymentMethod.mpesa
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text("PayStack"),
                          selected: selectedPaymentMethod == PaymentMethod.paystack,
                          onSelected: (selected) {
                            setState(() {
                              selectedPaymentMethod = PaymentMethod.paystack;
                            });
                          },
                          selectedColor: Colors.blue,
                          labelStyle: TextStyle(
                            color: selectedPaymentMethod == PaymentMethod.paystack
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                children: [
                  // Send Payment Request Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: isSendingStk
                          ? null
                          : selectedPaymentMethod == PaymentMethod.mpesa
                          ? _sendStkPush
                          : _processPaystackPayment,
                      icon: isSendingStk
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                          : Icon(
                        selectedPaymentMethod == PaymentMethod.mpesa
                            ? Icons.send
                            : Icons.payment,
                        size: 20,
                      ),
                      label: Text(
                        isSendingStk
                            ? "Processing..."
                            : selectedPaymentMethod == PaymentMethod.mpesa
                            ? "Send M-Pesa STK Push"
                            : "Process PayStack Payment",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedPaymentMethod == PaymentMethod.mpesa
                            ? Colors.green
                            : Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Generate QR Code Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _generatePaymentQRCode,
                      icon: const Icon(Icons.qr_code, size: 20),
                      label: const Text(
                        "Generate Payment QR Code",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // QR Code Display
            if (showQrCode && generatedPaymentLink != null)
              Column(
                children: [
                  Text(
                    "Scan to pay with ${selectedPaymentMethod == PaymentMethod.mpesa ? 'M-Pesa' : 'PayStack'}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Amount: Ksh ${amountController.text}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: QrImageView(
                      data: generatedPaymentLink!,
                      version: QrVersions.auto,
                      size: 200.0,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Scanning will automatically initiate ${selectedPaymentMethod == PaymentMethod.mpesa ? 'an M-Pesa STK Push' : 'a PayStack payment'}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("Processing..."),
          ],
        ),
      ),
    );
  }
}

enum PaymentMethod {
  mpesa,
  paystack,
}