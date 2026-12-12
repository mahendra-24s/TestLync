import 'package:flutter/material.dart';

import '../../../models/address.dart';
import '../../../models/booking.dart';
import '../../../repositories/address_repository.dart';
//import '../../../repositories/booking_repository.dart';
import '../../payment/screens/payment_screen.dart';

class AddressScreen extends StatefulWidget {
  final Booking booking;

  const AddressScreen({super.key, required this.booking});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final AddressRepository repository = AddressRepository();

  List<Address> addresses = [];

  bool loading = true;

  Address? selectedAddress;

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    final data = await repository.getAddresses();

    setState(() {
      addresses = data;

      if (addresses.isNotEmpty) {
        selectedAddress = addresses.first;
      }

      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Address")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: RadioGroup<Address>(
                      groupValue: selectedAddress,
                      onChanged: (value) {
                        setState(() {
                          selectedAddress = value;
                        });
                      },
                      child: ListView.builder(
                        itemCount: addresses.length,
                        itemBuilder: (context, index) {
                          final address = addresses[index];

                          return RadioListTile<Address>(
                            value: address,
                            title: Text(address.label),
                            subtitle: Text(
                              "${address.address}\n${address.city}, ${address.state} ${address.pincode}",
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: selectedAddress == null
                          ? null
                          : () async {
                              // Save selected address
                              // Save selected address
                              widget.booking.addressId = selectedAddress!.id;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PaymentScreen(booking: widget.booking),
                                ),
                              );
                            },
                      child: const Text("Continue"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
