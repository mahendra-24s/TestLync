import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../models/booking.dart';
import '../../../repositories/booking_repository.dart';
import '../services/razorpay_service.dart';

class PaymentScreen extends StatefulWidget {
  final Booking booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final RazorpayService razorpay = RazorpayService();
  final BookingRepository repository = BookingRepository();

  @override
  void initState() {
    super.initState();

    razorpay.initialize(
      onSuccess: _handlePaymentSuccess,
      onFailure: _handlePaymentFailure,
      onExternalWallet: _handleExternalWallet,
    );
  }

  @override
  void dispose() {
    razorpay.dispose();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await repository.createBooking(
      widget.booking,
      paymentId: response.paymentId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Payment Successful 🎉")));

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _handlePaymentFailure(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Payment Failed: ${response.message ?? 'Unknown error'}"),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  void _startPayment() {
    razorpay.openCheckout(
      key: 'rzp_test_TJdOTr0DF3JLmv',
      amount: widget.booking.price,
      name: 'MedDev',
      description: widget.booking.testName,
      email: 'test@example.com',
      contact: '9999999999',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),

            const Icon(
              Icons.account_balance_wallet,
              size: 90,
              color: Colors.blue,
            ),

            const SizedBox(height: 30),

            const Text("Amount to Pay", style: TextStyle(fontSize: 20)),

            const SizedBox(height: 10),

            Text(
              "₹${widget.booking.price.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: _startPayment,
                child: const Text("Proceed to Pay"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
