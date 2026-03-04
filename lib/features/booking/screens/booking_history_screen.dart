import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/booking_model.dart';
import 'package:homeease/core/models/service_provider_model.dart';
import 'package:homeease/core/routes/app_routes.dart';
import 'package:homeease/core/utils/app_constants.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  String selectedFilter = 'upcoming';
  final dateFormat = DateFormat.MMMd();

  List<BookingModel> get _filteredBookings {
    final now = DateTime.now();
    switch (selectedFilter) {
      case 'completed':
        return mockBookings.where((b) => b.isCompleted).toList();
      case 'cancelled':
        return mockBookings.where((b) => b.isCancelled).toList();
      default:
        return mockBookings.where((b) => b.scheduledDate.isAfter(now)).toList();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case AppConstants.completed:
        return Colors.green;
      case AppConstants.cancelled:
        return Colors.red;
      case AppConstants.inProgress:
        return Colors.orange;
      default:
        return Colors.indigo;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking History'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'upcoming', label: Text('Upcoming')),
                ButtonSegment(value: 'completed', label: Text('Completed')),
                ButtonSegment(value: 'cancelled', label: Text('Cancelled')),
              ],
              selected: {selectedFilter},
              onSelectionChanged: (value) =>
                  setState(() => selectedFilter = value.first),
            ),
          ),
          Expanded(
            child: _filteredBookings.isEmpty
                ? const _EmptyBookings()
                : ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = _filteredBookings[index];
                      final provider = mockServiceProviders.firstWhere(
                        (sp) => sp.id == booking.serviceProviderId,
                        orElse: () => mockServiceProviders.first,
                      );
                      return _BookingTile(
                        booking: booking,
                        provider: provider,
                        dateFormat: dateFormat,
                        statusColor: _statusColor(booking.status),
                        onTap: () {
                          AppRoutes.push(
                            context,
                            AppRoutes.bookingDetail,
                            arguments: booking.id,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final BookingModel booking;
  final ServiceProviderModel provider;
  final DateFormat dateFormat;
  final Color statusColor;
  final VoidCallback onTap;

  const _BookingTile({
    required this.booking,
    required this.provider,
    required this.dateFormat,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.15),
          child: Icon(Icons.calendar_month, color: statusColor),
        ),
        title: Text(provider.businessName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${dateFormat.format(booking.scheduledDate)} • '
                '${booking.scheduledTime}'),
            Text(
              booking.pickupAddress,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Column(
          children: [
            Chip(
              label: Text(booking.status.toUpperCase()),
              backgroundColor: statusColor.withOpacity(0.1),
              labelStyle: TextStyle(color: statusColor),
            ),
            const SizedBox(height: 6),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  const _EmptyBookings();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No bookings to show',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Book a service to see it listed here.'),
          ],
        ),
      ),
    );
  }
}






