import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/booking_model.dart';
import 'package:homeease/core/models/service_provider_model.dart';
import 'package:homeease/core/utils/app_constants.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;

  const BookingDetailScreen({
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

  Color _statusColor(BuildContext context) {
    switch (_booking.status) {
      case AppConstants.confirmed:
        return Colors.indigo;
      case AppConstants.inProgress:
        return Colors.orange;
      case AppConstants.completed:
        return Colors.green;
      case AppConstants.cancelled:
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMEd();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {},
            tooltip: 'Download summary',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: _statusColor(context).withOpacity(0.08),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: _statusColor(context).withOpacity(0.2),
                  child: Icon(
                    Icons.event_available,
                    color: _statusColor(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _humanizeStatus(_booking.status),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Scheduled on ${dateFormat.format(_booking.scheduledDate)} at ${_booking.scheduledTime}',
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(_booking.serviceType.replaceAll('_', ' ')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(context, 'Service Provider'),
          const SizedBox(height: 12),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.storefront_outlined),
            ),
            title: Text(_provider.businessName),
            subtitle: Text(_provider.phone),
            trailing: IconButton(
              icon: const Icon(Icons.phone),
              onPressed: () {},
            ),
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Addresses'),
          const SizedBox(height: 12),
          _addressTile(
            context,
            icon: Icons.my_location,
            title: 'Pickup / Service',
            subtitle: _booking.pickupAddress,
          ),
          if (_booking.serviceType == AppConstants.packersMovers)
            _addressTile(
              context,
              icon: Icons.location_on,
              title: 'Delivery',
              subtitle: _booking.deliveryAddress,
            ),
          const Divider(height: 32),
          _sectionTitle(context, 'Booking Timeline'),
          const SizedBox(height: 12),
          _timelineTile(
            context,
            title: 'Created',
            subtitle: dateFormat.format(_booking.createdAt),
            isCompleted: true,
          ),
          _timelineTile(
            context,
            title: 'Confirmed',
            subtitle: 'Provider accepted the job',
            isCompleted: _booking.status != AppConstants.pending,
          ),
          _timelineTile(
            context,
            title: 'In Progress',
            subtitle: 'Team assigned & en route',
            isCompleted: _booking.status == AppConstants.inProgress ||
                _booking.status == AppConstants.completed,
          ),
          _timelineTile(
            context,
            title: 'Completed',
            subtitle: _booking.completedAt != null
                ? dateFormat.format(_booking.completedAt!)
                : 'Awaiting completion',
            isCompleted: _booking.status == AppConstants.completed,
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Cost & Payment'),
          const SizedBox(height: 12),
          _infoRow('Estimated Cost',
              '₹${_booking.estimatedCost.toStringAsFixed(0)}'),
          _infoRow(
            'Final Cost',
            _booking.finalCost == 0
                ? '--'
                : '₹${_booking.finalCost.toStringAsFixed(0)}',
          ),
          _infoRow('Payment Method', _booking.paymentMethod.toUpperCase()),
          _infoRow('Payment Status', _booking.paymentStatus.toUpperCase()),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.support_agent_outlined),
            label: const Text('Need Help? Contact Support'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _addressTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.navigation_outlined),
          onPressed: () {},
        ),
      ),
    );
  }

  Widget _timelineTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isCompleted,
  }) {
    return ListTile(
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: isCompleted
            ? Colors.green
            : Theme.of(context).colorScheme.outlineVariant,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _humanizeStatus(String status) {
    switch (status) {
      case AppConstants.pending:
        return 'Awaiting Confirmation';
      case AppConstants.confirmed:
        return 'Confirmed';
      case AppConstants.inProgress:
        return 'In Progress';
      case AppConstants.completed:
        return 'Completed';
      case AppConstants.cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}






