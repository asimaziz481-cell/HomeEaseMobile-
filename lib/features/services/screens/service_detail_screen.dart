import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/service_provider_model.dart';
import 'package:homeease/core/providers/service_provider.dart';
import 'package:homeease/core/routes/app_routes.dart';
import 'package:homeease/core/utils/app_constants.dart';

class ServiceDetailScreen extends StatelessWidget {
  final String serviceProviderId;

  const ServiceDetailScreen({
    super.key,
    required this.serviceProviderId,
  });

  ServiceProviderModel _resolveProvider(BuildContext context) {
    final provider = Provider.of<ServiceProviderProvider>(context);
    return provider.serviceProviders.firstWhere(
      (sp) => sp.id == serviceProviderId,
      orElse: () => mockServiceProviders.firstWhere(
        (sp) => sp.id == serviceProviderId,
        orElse: () => mockServiceProviders.first,
      ),
    );
  }

  String _serviceTitle(String type) {
    switch (type) {
      case AppConstants.packersMovers:
        return 'Packers & Movers';
      case AppConstants.mechanics:
        return 'Mechanic';
      case AppConstants.electricians:
        return 'Electrician';
      case AppConstants.technicians:
        return 'Technician';
      default:
        return 'Service Provider';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveProvider(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: colorScheme.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(provider.businessName),
              background: provider.images.isNotEmpty
                  ? PageView.builder(
                      itemCount: provider.images.length,
                      itemBuilder: (context, index) {
                        return Image.network(
                          provider.images[index],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: colorScheme.primary),
                        );
                      },
                    )
                  : Container(
                      color: colorScheme.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.storefront,
                        color: colorScheme.onPrimary,
                        size: 100,
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _infoChip(
                        context,
                        icon: Icons.star,
                        label: provider.rating.toStringAsFixed(1),
                        subtitle: '${provider.totalReviews} reviews',
                        color: Colors.amber,
                      ),
                      _infoChip(
                        context,
                        icon: Icons.category_outlined,
                        label: _serviceTitle(provider.serviceType),
                        subtitle: provider.services.first,
                      ),
                      _infoChip(
                        context,
                        icon: Icons.currency_rupee,
                        label: 'Starts ₹${provider.minimumCharge.toStringAsFixed(0)}',
                        subtitle: '₹${provider.hourlyRate.toStringAsFixed(0)}/hr',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    provider.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(context, 'Top Services'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: provider.services
                        .map((service) => Chip(label: Text(service)))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(context, 'Contact & Location'),
                  const SizedBox(height: 12),
                  _contactTile(
                    context,
                    icon: Icons.phone_outlined,
                    title: provider.phone,
                    subtitle: 'Tap to call',
                    onTap: () {},
                  ),
                  _contactTile(
                    context,
                    icon: Icons.email_outlined,
                    title: provider.email,
                    subtitle: 'Email support',
                    onTap: () {},
                  ),
                  _contactTile(
                    context,
                    icon: Icons.location_on_outlined,
                    title: provider.address,
                    subtitle:
                        'Tap to view on map (${provider.latitude.toStringAsFixed(3)}, ${provider.longitude.toStringAsFixed(3)})',
                    onTap: () {},
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(context, 'Working Hours'),
                  const SizedBox(height: 12),
                  Column(
                    children: provider.workingHours
                        .map(
                          (slot) => ListTile(
                            leading: const Icon(Icons.access_time),
                            title: Text(slot.split(',').first),
                            subtitle: Text(
                              slot.contains(',')
                                  ? slot.split(',')[1].trim()
                                  : 'All Days',
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle(context, 'Why customers love us'),
                  const SizedBox(height: 12),
                  _highlightCard(
                    context,
                    icon: Icons.verified,
                    title: 'Verified & Trusted',
                    description:
                        'Background verified professionals with transparent pricing and live tracking.',
                  ),
                  const SizedBox(height: 12),
                  _highlightCard(
                    context,
                    icon: Icons.timer,
                    title: 'On-time Guarantee',
                    description:
                        'Average response time under 30 minutes and dedicated support for every job.',
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.message_outlined),
                          label: const Text('Chat'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              AppRoutes.push(context, AppRoutes.booking),
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: const Text('Book Now'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AppRoutes.push(context, AppRoutes.booking),
        icon: const Icon(Icons.bolt),
        label: const Text('Instant Booking'),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _infoChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? subtitle,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: (color ?? Theme.of(context).colorScheme.primary)
            .withOpacity(0.08),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color ?? Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _highlightCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary
                .withOpacity(0.1),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}






