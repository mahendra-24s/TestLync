import 'package:flutter/material.dart';
import '../../../models/diagnostic_center.dart';
import '../../../models/medical_test.dart';
import '../../../repositories/medical_test_repository.dart';
import '../widgets/test_card.dart';
import 'booking_screen.dart';
import '../../../models/booking.dart';

class CenterDetailsScreen extends StatefulWidget {
  final DiagnosticCenter center;

  const CenterDetailsScreen({super.key, required this.center});

  @override
  State<CenterDetailsScreen> createState() => _CenterDetailsScreenState();
}

class _CenterDetailsScreenState extends State<CenterDetailsScreen> {
  final repository = MedicalTestRepository();

  List<MedicalTest> tests = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadTests();
  }

  Future<void> loadTests() async {
    tests = await repository.getTestsByCenter(widget.center.id);

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.center.name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.center.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(widget.center.address),

            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),

                const SizedBox(width: 5),

                Text(widget.center.rating.toString()),

                const SizedBox(width: 20),

                if (widget.center.homeCollection)
                  const Chip(label: Text("Home Collection")),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Available Tests",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: tests.length,
                      itemBuilder: (context, index) {
                        final test = tests[index];

                        return TestCard(
                          test: test,
                          onBook: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingScreen(
                                  booking: Booking(
                                    centerId: widget.center.id,
                                    centerName: widget.center.name,
                                    testId: test.id,
                                    testName: test.name,
                                    price: test.price,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
