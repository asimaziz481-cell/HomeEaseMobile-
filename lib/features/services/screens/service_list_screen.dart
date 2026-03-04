import 'package:flutter/material.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/service_provider_model.dart';
import 'package:homeease/core/routes/app_routes.dart';

class ServiceListScreen extends StatefulWidget {
  final String serviceType;

  const ServiceListScreen({
    super.key,
    required this.serviceType,
  });

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  String searchText = '';
  bool availableOnly = false;
  final TextEditingController _searchController = TextEditingController();

  List<ServiceProviderModel> _filterProviders(List<ServiceProviderModel> providers) {
    return providers.where((provider) {
      final matchesType = provider.serviceType == widget.serviceType;
      final matchesAvailability = !availableOnly || provider.isAvailable;
      final matchesQuery = provider.businessName
          .toLowerCase()
          .contains(searchText.toLowerCase()) ||
          provider.description.toLowerCase().contains(searchText.toLowerCase());
      return matchesType && matchesAvailability && matchesQuery;
    }).toList();
  }

  String _serviceTitle(String type) {
    switch (type) {
      case 'packersMovers':
        return 'Packers & Movers';
      case 'mechanics':
        return 'Mechanics';
      case 'electricians':
        return 'Electricians';
      case 'technicians':
        return 'Technicians';
      default:
        return 'Services';
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = mockServiceProviders;
    final filtered = _filterProviders(providers);

    return Scaffold(
      appBar: AppBar(
        title: Text(_serviceTitle(widget.serviceType)),
        actions: [
          IconButton(
            tooltip: 'Toggle Availability',
            onPressed: () {
              setState(() => availableOnly = !availableOnly);
            },
            icon: Icon(
              availableOnly ? Icons.toggle_on : Icons.toggle_off_outlined,
              size: 28,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchText = value),
              decoration: InputDecoration(
                hintText: 'Search for providers or services...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => searchText = '');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.people_alt_outlined, size: 18),
                  label: Text('${filtered.length} providers'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: availableOnly,
                  onSelected: (value) => setState(() => availableOnly = value),
                  label: const Text('Available now'),
                  avatar: Icon(
                    Icons.bolt,
                    size: 18,
                    color: availableOnly
                        ? Colors.amber
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(
              title: 'No providers found',
              subtitle: 'Try adjusting your filters or search query.',
              onRefresh: () {
                setState(() {}); // Just refresh mock data
              },
            )
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final provider = filtered[index];
                return _ServiceProviderCard(
                  provider: provider,
                  onTap: () {
                    AppRoutes.push(
                      context,
                      AppRoutes.serviceDetail,
                      arguments: provider.id,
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

class _ServiceProviderCard extends StatelessWidget {
  final ServiceProviderModel provider;
  final VoidCallback onTap;

  const _ServiceProviderCard({
    required this.provider,
    required this.onTap,
  });

  Widget _infoChip(IconData icon, String label, BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: Theme.of(context).chipTheme.backgroundColor?.withOpacity(0.2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: provider.images.isNotEmpty
                  ? Image.network(
                provider.images.first,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: colorScheme.primary.withOpacity(0.1),
                  child: Icon(Icons.storefront, color: colorScheme.primary, size: 48),
                ),
              )
                  : Container(
                height: 180,
                color: colorScheme.primary.withOpacity(0.1),
                child: Icon(Icons.storefront, color: colorScheme.primary, size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.businessName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.location_on, provider.address, context),
                      _infoChip(Icons.currency_rupee, 'From ₹${provider.minimumCharge.toStringAsFixed(0)}', context),
                      _infoChip(Icons.schedule, provider.workingHours.first, context),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onTap,
                          icon: const Icon(Icons.info_outline),
                          label: const Text('View Details'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => AppRoutes.push(context, AppRoutes.booking),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.secondary,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        child: const Text('Book'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onRefresh;

  const _EmptyState({required this.title, required this.subtitle, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_outlined, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
