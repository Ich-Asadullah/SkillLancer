import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EarningsScreen extends StatelessWidget {
  final List<dynamic> ordersHistory;
  const EarningsScreen({super.key, required this.ordersHistory});

  @override
  Widget build(BuildContext context) {
    final sortedHistory = List.from(ordersHistory)
      ..sort((a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Earnings History", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: sortedHistory.isEmpty
          ? const Center(
              child: Text("No earnings recorded yet.", style: TextStyle(color: Colors.white70, fontSize: 18)),
            )
          : ListView.builder(
              itemCount: sortedHistory.length,
              itemBuilder: (context, index) {
                final order = sortedHistory[index];
                return _buildEarningTile(order);
              },
            ),
    );
  }

  Widget _buildEarningTile(Map<String, dynamic> order) {
    final date = DateFormat('MMMM dd, yyyy').format(DateTime.parse(order['date']));
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      title: Text(
        "Order from ${order['client_name']}",
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        date,
        style: const TextStyle(color: Colors.white70),
      ),
      trailing: Text(
        "+\$${order['amount']}",
        style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}