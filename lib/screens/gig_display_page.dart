import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'chat_detail_screen.dart';

class GigDisplayPage extends StatelessWidget {
  final Map<String, dynamic> gig;
  final String currentUserType;
  final String currentUsername;

  const GigDisplayPage({
    super.key,
    required this.gig,
    required this.currentUserType,
    required this.currentUsername,
  });

  void _showFreelancerProfile(BuildContext context, String freelancerUsername) async {
    final freelancerProfile = await JsonService.getFreelancerProfile(freelancerUsername);
    if (freelancerProfile == null) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) {
        double avgRating = (freelancerProfile['orders_history'] as List).isEmpty ? 0.0 : (freelancerProfile['orders_history'] as List).map((o) => o['rating']).reduce((a, b) => a + b) / (freelancerProfile['orders_history'] as List).length;

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(freelancerUsername, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(leading: const Icon(Icons.email, color: Colors.white70), title: Text(freelancerProfile['email'] ?? 'Not available', style: const TextStyle(color: Colors.white))),
              ListTile(leading: const Icon(Icons.receipt_long, color: Colors.white70), title: Text("${(freelancerProfile['orders_history'] as List).length} Orders Completed", style: const TextStyle(color: Colors.white))),
              ListTile(leading: const Icon(Icons.star, color: Colors.white70), title: Text("Rating: ${avgRating.toStringAsFixed(1)} / 5.0", style: const TextStyle(color: Colors.white))),
            ],
          ),
        );
      }
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'gig_image_${gig['id']}',
              child: Image.network(
                gig['image_url'],
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gig['title'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPricingRow(gig['min_price'], gig['max_price']),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Text(
                    gig['description'] ?? 'No description provided.', 
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: currentUserType == 'Client'
        ? BottomAppBar(
            color: Colors.black,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
                    label: const Text("View Freelancer", style: TextStyle(color: Colors.white)),
                    onPressed: () => _showFreelancerProfile(context, gig['freelancer_username']),
                  ),
                  FloatingActionButton(
                    onPressed: () async {
                      final chat = await JsonService.getOrCreateChat(currentUsername, gig['freelancer_username']);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(
                            chatData: chat,
                            currentUsername: currentUsername,
                            currentUserType: currentUserType
                          ),
                        ),
                      );
                    },
                    backgroundColor: Colors.blueAccent,
                    child: const Icon(Icons.message, color: Colors.white),
                  ),
                ],
              ),
            ),
          )
        : null,
    );
  }

  Widget _buildPricingRow(int min, int max) {
    return Row(
      children: [
        const Icon(Icons.monetization_on_outlined, color: Colors.green, size: 20),
        const SizedBox(width: 8),
        Text(
          "\$$min - \$$max",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          " (Price Range)",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}