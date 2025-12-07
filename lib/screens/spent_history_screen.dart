import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SpentHistoryScreen extends StatelessWidget {
  final List<dynamic> spentHistory;
  const SpentHistoryScreen({super.key, required this.spentHistory});

  @override
  Widget build(BuildContext context) {
    final sortedHistory = List.from(spentHistory)
      ..sort((a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Spending History", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: sortedHistory.isEmpty
          ? const Center(
              child: Text("You haven't made any purchases yet.", style: TextStyle(color: Colors.white70, fontSize: 18)),
            )
          : ListView.builder(
              itemCount: sortedHistory.length,
              itemBuilder: (context, index) {
                final purchase = sortedHistory[index];
                return _buildSpendingTile(purchase);
              },
            ),
    );
  }

  Widget _buildSpendingTile(Map<String, dynamic> purchase) {
    final date = DateFormat('MMMM dd, yyyy').format(DateTime.parse(purchase['date']));
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: Icon(Icons.receipt_long, color: Colors.grey[400]),
      title: Text(
        "Order to ${purchase['freelancer_name']}",
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        date,
        style: const TextStyle(color: Colors.white70),
      ),
      trailing: Text(
        "-\$${purchase['amount']}",
        style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}