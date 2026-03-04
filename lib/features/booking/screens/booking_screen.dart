import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/utils/app_constants.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _deliveryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedServiceType = AppConstants.packersMovers;
  String? _selectedProvider;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  final List<String> _selectedServices = [];
  bool _needPacking = true;
  bool _needUnpacking = true;
  double? _estimatedCost;

  List<String> get _serviceTypeOptions => [
        AppConstants.packersMovers,
        AppConstants.mechanics,
        AppConstants.electricians,
        AppConstants.technicians,
      ];

  List<String> get _serviceLabels => [
        'Packing',
        'Transportation',
        'Installation',
        'Emergency support',
        'Cleaning',
        'Storage',
      ];

  @override
  void initState() {
    super.initState();
    _selectedProvider = mockServiceProviders
        .firstWhere((sp) => sp.serviceType == _selectedServiceType)
        .id;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _deliveryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _calculateEstimate() {
    double baseCost;
    switch (_selectedServiceType) {
      case AppConstants.packersMovers:
        baseCost = 8000;
        break;
      case AppConstants.mechanics:
        baseCost = 2000;
        break;
      case AppConstants.electricians:
        baseCost = 1200;
        break;
      case AppConstants.technicians:
        baseCost = 1500;
        break;
      default:
        baseCost = 1000;
    }
    baseCost += _selectedServices.length * 400;
    if (_needPacking) baseCost += 1500;
    if (_needUnpacking) baseCost += 1200;
    setState(() => _estimatedCost = baseCost);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _calculateEstimate();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _summaryRow('Service', _selectedServiceType),
            _summaryRow('Provider',
                mockServiceProviders.firstWhere((sp) => sp.id == _selectedProvider).businessName),
            _summaryRow('Schedule',
                '${DateFormat.yMMMEd().format(_selectedDate)}, ${_selectedTime.format(context)}'),
            _summaryRow('Pickup', _pickupController.text),
            if (_selectedServiceType == AppConstants.packersMovers)
              _summaryRow('Delivery', _deliveryController.text),
            _summaryRow('Services', _selectedServices.join(', ')),
            _summaryRow(
              'Estimated Cost',
              _estimatedCost == null
                  ? '--'
                  : '₹${_estimatedCost!.toStringAsFixed(0)}',
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Booking request submitted!'),
                  ),
                );
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Confirm Booking'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Service'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionTitle(context, 'Service Details'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedServiceType,
              decoration: const InputDecoration(
                labelText: 'Select service type',
                border: OutlineInputBorder(),
              ),
              items: _serviceTypeOptions
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(_humanizeServiceType(type)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedServiceType = value;
                  _selectedProvider = mockServiceProviders
                      .firstWhere((sp) => sp.serviceType == value)
                      .id;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedProvider,
              decoration: const InputDecoration(
                labelText: 'Preferred provider',
                border: OutlineInputBorder(),
              ),
              items: mockServiceProviders
                  .where((sp) => sp.serviceType == _selectedServiceType)
                  .map(
                    (sp) => DropdownMenuItem(
                      value: sp.id,
                      child: Text(sp.businessName),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedProvider = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _serviceLabels
                  .map(
                    (service) => FilterChip(
                      selected: _selectedServices.contains(service),
                      onSelected: (value) {
                        setState(() {
                          if (value) {
                            _selectedServices.add(service);
                          } else {
                            _selectedServices.remove(service);
                          }
                        });
                      },
                      label: Text(service),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _sectionTitle(context, 'Schedule'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(0),
                    leading: const Icon(Icons.calendar_month_outlined),
                    title: const Text('Date'),
                    subtitle: Text(DateFormat.yMMMEd().format(_selectedDate)),
                    onTap: _pickDate,
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(0),
                    leading: const Icon(Icons.schedule),
                    title: const Text('Time'),
                    subtitle: Text(_selectedTime.format(context)),
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _sectionTitle(context, 'Locations'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pickupController,
              decoration: const InputDecoration(
                labelText: 'Pickup / Service Address',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Address is required' : null,
            ),
            if (_selectedServiceType == AppConstants.packersMovers) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _deliveryController,
                decoration: const InputDecoration(
                  labelText: 'Destination Address',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              value: _needPacking,
              title: const Text('Packing Service'),
              onChanged: (value) => setState(() => _needPacking = value),
            ),
            SwitchListTile.adaptive(
              value: _needUnpacking,
              title: const Text('Unpacking Service'),
              onChanged: (value) => setState(() => _needUnpacking = value),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Additional details',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            if (_estimatedCost != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.currency_rupee, size: 32),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Estimated Cost'),
                        Text(
                          '₹${_estimatedCost!.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Submit Booking Request'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  String _humanizeServiceType(String type) {
    switch (type) {
      case AppConstants.packersMovers:
        return 'Packers & Movers';
      case AppConstants.mechanics:
        return 'Mechanics';
      case AppConstants.electricians:
        return 'Electricians';
      case AppConstants.technicians:
        return 'Technicians';
      default:
        return 'Service';
    }
  }
}






