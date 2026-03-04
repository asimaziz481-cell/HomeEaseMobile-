import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/booking_model.dart';
import 'package:homeease/core/models/service_provider_model.dart';

class TrackingScreen extends StatelessWidget {
  final String bookingId;

  const TrackingScreen({
    super.key,
    required this.bookingId,
  });

  BookingModel get _booking =>
      mockBookings.firstWhere((booking) => booking.id == bookingId,
          orElse: () => mockBookings.first);

  ServiceProviderModel get _provider => mockServiceProviders.firstWhere(
        (sp) => sp.id == _booking.serviceProviderId,
        orElse: () => mockServiceProviders.first,
      );

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.jm();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {},
            tooltip: 'Center map',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.map, size: 48, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'Live map preview (connect Maps SDK)',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: const Icon(Icons.store),
                    ),
                    title: Text(_provider.businessName),
                    subtitle: Text('Assigned team • ETA 35 mins'),
                    trailing: IconButton(
                      icon: const Icon(Icons.phone),
                      onPressed: () {},
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Current Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _statusChip('Team dispatched', true, dateFormat.format(DateTime.now().subtract(const Duration(minutes: 10)))),
                _statusChip('Arriving at pickup', true, 'ETA 35 mins'),
                _statusChip('Loading in progress', false, 'Pending'),
                _statusChip('Delivery & setup', false, 'Pending'),
                const SizedBox(height: 20),
                Text(
                  'Live Updates',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _updateTile(
                  icon: Icons.local_shipping,
                  title: 'Vehicle assigned',
                  subtitle: 'Truck #MH01AB1234 with 3 helpers',
                  time: dateFormat.format(DateTime.now().subtract(const Duration(minutes: 25))),
                ),
                _updateTile(
                  icon: Icons.support_agent,
                  title: 'Coordinator Ananya connected',
                  subtitle: 'Reach her at +91 90909 90909',
                  time: dateFormat.format(DateTime.now().subtract(const Duration(minutes: 40))),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('Chat'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.support_agent),
                        label: const Text('Call Support'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, bool completed, String time) {
    return ListTile(
      leading: Icon(
        completed ? Icons.check_circle : Icons.radio_button_unchecked,
        color: completed ? Colors.green : Colors.grey,
      ),
      title: Text(label),
      subtitle: Text(time),
    );
  }

  Widget _updateTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return ListTile(
      leading: CircleAvatar(
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(time),
    );
  }
}






