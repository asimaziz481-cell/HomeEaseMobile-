import 'package:flutter/material.dart';
import 'package:homeease/core/services/ai_estimation_service.dart';
import 'package:homeease/core/utils/app_constants.dart';

class EstimationScreen extends StatefulWidget {
  final String serviceType;

  const EstimationScreen({
    super.key,
    required this.serviceType,
  });

  @override
  State<EstimationScreen> createState() => _EstimationScreenState();
}

class _EstimationScreenState extends State<EstimationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _distanceController =
      TextEditingController(text: '12');
  final TextEditingController _roomsController =
      TextEditingController(text: '2');
  final TextEditingController _itemsController =
      TextEditingController(text: 'Sofa, TV, Table');
  final TextEditingController _issueController =
      TextEditingController(text: 'Engine overheating');
  bool _isEmergency = false;
  String _movingType = 'local';
  Map<String, dynamic>? _estimationResult;
  bool _isLoading = false;

  @override
  void dispose() {
    _distanceController.dispose();
    _roomsController.dispose();
    _itemsController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  Future<void> _estimate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _estimationResult = null;
    });

    try {
      Map<String, dynamic> result;
      switch (widget.serviceType) {
        case AppConstants.packersMovers:
          result = await AIEstimationService.estimatePackersMoversCost(
            distanceInKm: int.parse(_distanceController.text),
            numberOfRooms: int.parse(_roomsController.text),
            items: _itemsController.text
                .split(',')
                .map((e) => e.trim())
                .where((element) => element.isNotEmpty)
                .toList(),
            movingType: _movingType,
            isPackingRequired: true,
            isUnpackingRequired: true,
          );
          break;
        case AppConstants.mechanics:
          result = await AIEstimationService.estimateMechanicsCost(
            vehicleType: 'car',
            issueType: 'engine',
            severity: 'moderate',
            isEmergency: _isEmergency,
            distanceToWorkshop: int.parse(_distanceController.text),
          );
          break;
        case AppConstants.electricians:
          result = await AIEstimationService.estimateElectriciansCost(
            services: ['installation'],
            numberOfPoints: int.parse(_roomsController.text),
            complexity: 'moderate',
            isEmergency: _isEmergency,
            distanceToLocation: int.parse(_distanceController.text),
          );
          break;
        default:
          result = await AIEstimationService.estimateTechniciansCost(
            services: ['repair'],
            deviceType: 'ac',
            issueType: 'cooling',
            isOnSite: true,
            distanceToLocation: int.parse(_distanceController.text),
          );
      }
      setState(() => _estimationResult = result);
    } catch (_) {
      setState(() => _estimationResult = {
            'estimatedCost': 0,
            'confidence': 0,
            'estimatedTime': '--',
            'breakdown': const {'baseCost': 0}
          });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Cost Estimation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Tell us about your requirement',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _distanceController,
              decoration: const InputDecoration(
                labelText: 'Distance / Reach (KM)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) => value == null || value.isEmpty
                  ? 'Distance required'
                  : null,
            ),
            const SizedBox(height: 12),
            if (widget.serviceType == AppConstants.packersMovers)
              Column(
                children: [
                  TextFormField(
                    controller: _roomsController,
                    decoration: const InputDecoration(
                      labelText: 'Number of rooms',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _itemsController,
                    decoration: const InputDecoration(
                      labelText: 'Items (comma separated)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _movingType,
                    items: const [
                      DropdownMenuItem(value: 'local', child: Text('Local')),
                      DropdownMenuItem(
                          value: 'interstate', child: Text('Interstate')),
                      DropdownMenuItem(
                          value: 'international', child: Text('International')),
                    ],
                    onChanged: (value) =>
                        setState(() => _movingType = value ?? 'local'),
                    decoration: const InputDecoration(
                      labelText: 'Moving type',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  TextFormField(
                    controller: _roomsController,
                    decoration: InputDecoration(
                      labelText: widget.serviceType == AppConstants.mechanics
                          ? 'Issue severity (1-5)'
                          : 'Number of points',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _issueController,
                    decoration: const InputDecoration(
                      labelText: 'Issue details',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              value: _isEmergency,
              onChanged: (value) => setState(() => _isEmergency = value),
              title: const Text('Is this an emergency service?'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isLoading ? null : _estimate,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.calculate_outlined),
              label: const Text('Estimate Now'),
            ),
            const SizedBox(height: 20),
            if (_estimationResult != null)
              _EstimationResultCard(result: _estimationResult!),
          ],
        ),
      ),
    );
  }
}

class _EstimationResultCard extends StatelessWidget {
  final Map<String, dynamic> result;

  const _EstimationResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final breakdown = result['breakdown'] as Map<String, dynamic>? ?? {};
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estimated Cost',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '₹${(result['estimatedCost'] as num?)?.toStringAsFixed(0) ?? '--'}',
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Confidence: ${(result['confidence'] as num?)?.toStringAsFixed(2) ?? '--'}',
            ),
            Text('Estimated Time: ${result['estimatedTime'] ?? '--'}'),
            const SizedBox(height: 16),
            Text(
              'Breakdown',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...breakdown.entries.map(
              (entry) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(entry.key),
                trailing: Text('₹${entry.value}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}






