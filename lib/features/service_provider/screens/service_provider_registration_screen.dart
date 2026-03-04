import 'package:flutter/material.dart';
import 'package:homeease/core/routes/app_routes.dart';
import 'package:homeease/core/utils/app_constants.dart';

class ServiceProviderRegistrationScreen extends StatefulWidget {
  const ServiceProviderRegistrationScreen({super.key});

  @override
  State<ServiceProviderRegistrationScreen> createState() =>
      _ServiceProviderRegistrationScreenState();
}

class _ServiceProviderRegistrationScreenState
    extends State<ServiceProviderRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _businessNameController =
  TextEditingController();
  final TextEditingController _descriptionController =
  TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String _selectedServiceType = AppConstants.packersMovers;
  bool _agreed = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || !_agreed) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registration submitted!')),
    );

    // 👉 Navigate to Service Provider Dashboard
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.serviceProviderDashboard,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Become a Service Partner'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Business details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // Business Name
            TextFormField(
              controller: _businessNameController,
              decoration: const InputDecoration(
                labelText: 'Business Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
              value == null || value.isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 12),

            // Service Type
            DropdownButtonFormField<String>(
              value: _selectedServiceType,
              decoration: const InputDecoration(
                labelText: 'Primary Service Category',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: AppConstants.packersMovers,
                  child: Text('Packers & Movers'),
                ),
                DropdownMenuItem(
                  value: AppConstants.mechanics,
                  child: Text('Mechanics'),
                ),
                DropdownMenuItem(
                  value: AppConstants.electricians,
                  child: Text('Electricians'),
                ),
                DropdownMenuItem(
                  value: AppConstants.technicians,
                  child: Text('Technicians'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedServiceType =
                      value ?? _selectedServiceType;
                });
              },
            ),

            const SizedBox(height: 12),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Short description',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Contact information',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // Address
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Business Address',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 12),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 20),

            // Agreement Checkbox
            CheckboxListTile(
              value: _agreed,
              onChanged: (value) {
                setState(() {
                  _agreed = value ?? false;
                });
              },
              title: const Text(
                'I confirm that the above information is accurate and agree to the HomeEase partner terms.',
              ),
            ),

            const SizedBox(height: 12),

            // Submit Button
            FilledButton(
              onPressed: _agreed ? _submit : null,
              child: const Text('Submit Application'),
            ),
          ],
        ),
      ),
    );
  }
}
