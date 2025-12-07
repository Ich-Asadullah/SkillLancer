import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'all_gigs_screen.dart';
import 'gig_display_page.dart';

class ClientDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const ClientDashboardScreen({super.key, required this.user});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  late Future<Map<String, dynamic>?> _clientProfileFuture;
  late Future<List<dynamic>> _featuredGigsFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _clientProfileFuture = JsonService.getClientProfile(widget.user['username']);
      _featuredGigsFuture = JsonService.getAllGigs().then((gigs) {
        gigs.shuffle();
        return gigs;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _clientProfileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Could not load profile.", style: TextStyle(color: Colors.white70)));
            }
            final profile = snapshot.data!;
            final spentHistory = profile['spent_history'] ?? [];
            final totalSpent = spentHistory.fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));

            return RefreshIndicator(
              onRefresh: () async => _refreshData(),
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildHeader(widget.user['username']),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _buildStatCard("Money Spent", "\$${totalSpent.toStringAsFixed(2)}", Icons.wallet_outlined, Colors.redAccent)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard("Orders Placed", spentHistory.length.toString(), Icons.receipt_long_outlined, Colors.blueAccent)),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildSectionHeader("Explore Services", "View All", () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AllGigsScreen(currentUser: widget.user)));
                  }),
                  const SizedBox(height: 12),
                  _buildGigsPreview(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGigsPreview() {
    return FutureBuilder<List<dynamic>>(
      future: _featuredGigsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox(height: 200, child: Center(child: Text("No services available yet.", style: TextStyle(color: Colors.white70))));
        }
        final gigs = snapshot.data!.take(5).toList();
        return SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: gigs.length,
            itemBuilder: (context, index) => _GigPreviewCard(
              gig: gigs[index],
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => GigDisplayPage(gig: gigs[index], currentUserType: 'Client',currentUsername: widget.user['username'],)));
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String username) {
    return Text("Welcome, $username", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold));
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String actionText, VoidCallback onActionPressed) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        TextButton(onPressed: onActionPressed, child: Text(actionText, style: const TextStyle(color: Colors.blueAccent, fontSize: 16))),
      ],
    );
  }
}

// A dedicated widget for the horizontal gig preview cards
class _GigPreviewCard extends StatelessWidget {
  final Map<String, dynamic> gig;
  final VoidCallback onTap;
  const _GigPreviewCard({required this.gig, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                gig['image_url'],
                height: 120,
                width: 150,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 120,
                  width: 150,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              gig['title'],
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              "\$${gig['min_price']}+",
              style: const TextStyle(color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}