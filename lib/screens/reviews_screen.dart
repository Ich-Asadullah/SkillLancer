import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReviewsScreen extends StatelessWidget {
  final List<dynamic> ordersHistory;
  const ReviewsScreen({super.key, required this.ordersHistory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Reviews", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ordersHistory.isEmpty
          ? const Center(
              child: Text("No reviews yet.", style: TextStyle(color: Colors.white70, fontSize: 18)),
            )
          : ListView.builder(
              itemCount: ordersHistory.length,
              itemBuilder: (context, index) {
                final order = ordersHistory[index];
                return _buildReviewCard(order);
              },
            ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> order) {
    final date = DateFormat('MMMM dd, yyyy').format(DateTime.parse(order['date']));
    final reviewText = order['review'] ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order['client_name'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Text(date, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (i) {
              return Icon(
                i < (order['rating'] ?? 0) ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 20,
              );
            }),
          ),
          if (reviewText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '"$reviewText"',
              style: TextStyle(color: Colors.white.withOpacity(0.85), fontStyle: FontStyle.italic, fontSize: 14),
            ),
          ]
        ],
      ),
    );
  }
}