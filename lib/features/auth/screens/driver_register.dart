import 'package:flutter/material.dart';
import 'package:homeease/core/widgets/custom_text_field.dart';
import 'package:homeease/core/widgets/loading_button.dart';

class DriverRegisterScreen extends StatefulWidget {
  const DriverRegisterScreen({super.key});

  @override
  State<DriverRegisterScreen> createState() => _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends State<DriverRegisterScreen> {

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cnicController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _vehicleTypeController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _serviceController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isHidePassword = true;
  bool _isHideConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Driver Signup"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Register as Driver",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            // Full Name
            CustomTextField(
              controller: _nameController,
              prefixIcon: Icons.person_outline,
              labelText: "Full Name",
              hintText: "Enter your full name",
            ),
            const SizedBox(height: 20),

            // CNIC
            CustomTextField(
              controller: _cnicController,
              prefixIcon: Icons.badge_outlined,
              labelText: "CNIC Number",
              hintText: "Enter CNIC (without dashes)",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // Phone
            CustomTextField(
              controller: _phoneController,
              prefixIcon: Icons.phone_outlined,
              labelText: "Phone Number",
              hintText: "03XX-XXXXXXX",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),

            const Divider(height: 40),

            // Vehicle Type
            CustomTextField(
              controller: _vehicleTypeController,
              prefixIcon: Icons.local_shipping_outlined,
              labelText: "Vehicle Type",
              hintText: "Suzuki, Shehzore, Hiace, Truck etc.",
            ),
            const SizedBox(height: 20),

            // Vehicle Model
            CustomTextField(
              controller: _vehicleModelController,
              prefixIcon: Icons.calendar_month_outlined,
              labelText: "Vehicle Model",
              hintText: "e.g. 2017",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // Vehicle Number
            CustomTextField(
              controller: _vehicleNumberController,
              prefixIcon: Icons.confirmation_number_outlined,
              labelText: "Vehicle Number",
              hintText: "LEA-1234",
            ),
            const SizedBox(height: 20),

            // Services Provided
            CustomTextField(
              controller: _serviceController,
              prefixIcon: Icons.home_repair_service_outlined,
              labelText: "Services You Provide",
              hintText: "Home Shifting, Furniture, Goods Transport...",
            ),
            const SizedBox(height: 20),

            const Divider(height: 40),

            // Password
            CustomTextField(
              controller: _passwordController,
              prefixIcon: Icons.lock_outline,
              labelText: "Password",
              hintText: "Enter password",
              obscureText: _isHidePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _isHidePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isHidePassword = !_isHidePassword;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),

            // Confirm Password
            CustomTextField(
              controller: _confirmPasswordController,
              prefixIcon: Icons.lock_outline,
              labelText: "Confirm Password",
              hintText: "Re-enter password",
              obscureText: _isHideConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _isHideConfirmPassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isHideConfirmPassword = !_isHideConfirmPassword;
                  });
                },
              ),
            ),

            const SizedBox(height: 40),

            LoadingButton(
              isLoading: _isLoading,
              text: "Create Account",
              onPressed: () {
                // TODO: Add Driver Signup Logic
              },
            ),
          ],
        ),
      ),
    );
  }
}
