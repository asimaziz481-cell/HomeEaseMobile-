import 'package:flutter/material.dart';

class PhoneVerificationScreen extends StatelessWidget {
  final String phoneNumber;

  const PhoneVerificationScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Verification'),
      ),
      body: const Center(
        child: Text('Phone Verification Screen'),
      ),
    );
  }
}








