import 'package:flutter/material.dart';

class FeedbackScreen extends StatefulWidget {
  final String bookingId;

  const FeedbackScreen({
    super.key,
    required this.bookingId,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  double overallRating = 4;
  double punctuality = 4;
  double professionalism = 4;
  double quality = 4;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  String _ratingLabel(double value) {
    if (value >= 4.5) return 'Excellent';
    if (value >= 3.5) return 'Great';
    if (value >= 2.5) return 'Average';
    if (value >= 1.5) return 'Poor';
    return 'Very Poor';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share your experience'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Overall Rating',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(
                    overallRating.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  Text(
                    _ratingLabel(overallRating),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: overallRating,
                    onChanged: (value) =>
                        setState(() => overallRating = value),
                    min: 1,
                    max: 5,
                    divisions: 8,
                    label: overallRating.toStringAsFixed(1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Rate individual aspects',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _aspectSlider(
            context,
            label: 'Punctuality',
            value: punctuality,
            onChanged: (value) => setState(() => punctuality = value),
          ),
          _aspectSlider(
            context,
            label: 'Professionalism',
            value: professionalism,
            onChanged: (value) => setState(() => professionalism = value),
          ),
          _aspectSlider(
            context,
            label: 'Service Quality',
            value: quality,
            onChanged: (value) => setState(() => quality = value),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _reviewController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Write your feedback',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback submitted. Thank you!')),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.send),
            label: const Text('Submit Feedback'),
          ),
        ],
      ),
    );
  }

  Widget _aspectSlider(
    BuildContext context, {
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label),
                Text(_ratingLabel(value)),
              ],
            ),
            Slider(
              value: value,
              min: 1,
              max: 5,
              divisions: 8,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}






