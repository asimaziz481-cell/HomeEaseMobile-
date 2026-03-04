import 'package:flutter/material.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/booking_model.dart';
import 'package:homeease/core/utils/app_constants.dart';

class ServiceProviderDashboardScreen extends StatelessWidget {
  const ServiceProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = mockServiceProviders.first;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _headerCard(context, provider),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(
                child: _StatCard(
                  title: 'Up-Jobs',
                  value: '8',
                  icon: Icons.event,
                  color: Colors.indigo,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Completed',
                  value: '42',
                  icon: Icons.verified,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Today\'s Jobs',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ..._todayJobs().isEmpty
              ? [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: const [
                          Icon(Icons.event_busy),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text('No jobs scheduled for today.'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]
              : _todayJobs()
                  .map((booking) => _JobTile(bookingId: booking.id))
                  .toList(),
          const SizedBox(height: 24),
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _QuickActionChip(
                icon: Icons.list_alt,
                label: 'View Requests',
              ),
              _QuickActionChip(
                icon: Icons.campaign,
                label: 'Send Update',
              ),
              _QuickActionChip(
                icon: Icons.people_alt,
                label: 'Team Rosters',
              ),
              _QuickActionChip(
                icon: Icons.payments,
                label: 'Payments',
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<BookingModel> _todayJobs() =>
      mockBookings.where((b) => b.isToday).toList();

  Widget _headerCard(BuildContext context, provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provider.businessName,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.white),
          ),
          Text(
            _serviceLabel(provider.serviceType),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(
                label: Text('${provider.rating} ★'),
                backgroundColor: Colors.white24,
                labelStyle: const TextStyle(color: Colors.white),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text('${provider.totalReviews} reviews'),
                backgroundColor: Colors.white24,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _serviceLabel(String type) {
    switch (type) {
      case AppConstants.packersMovers:
        return 'Packers & Movers';
      case AppConstants.mechanics:
        return 'Mechanic';
      case AppConstants.electricians:
        return 'Electrician';
      default:
        return 'Technician';
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withOpacity(0.1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: color),
              ),
              Text(title),
            ],
          ),
        ],
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  final String bookingId;

  const _JobTile({required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final booking = mockBookings.firstWhere((bk) => bk.id == bookingId);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.task_alt),
        title: Text(booking.pickupAddress),
        subtitle: Text('${booking.scheduledTime} • ${booking.serviceType}'),
        trailing: Chip(label: Text(booking.status)),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickActionChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: () {},
    );
  }
}






