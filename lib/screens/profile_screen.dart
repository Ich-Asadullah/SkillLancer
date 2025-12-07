import 'reviews_screen.dart';
import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'gigs_screen.dart';
import 'earnings_screen.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>?> _freelancerProfile;

  @override
  void initState() {
    super.initState();
    _freelancerProfile = JsonService.getFreelancerProfile(widget.user['username']);
  }

  void _refreshProfile() {
    setState(() {
      _freelancerProfile = JsonService.getFreelancerProfile(widget.user['username']);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _freelancerProfile,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Could not load profile.", style: TextStyle(color: Colors.white)));
            }
            final profile = snapshot.data!;
            return ListView(
              children: [
                _buildProfileHeader(
                  profile['username'],
                  profile['profile_image_url'],
                  profile['earnings'],
                ),
                const SizedBox(height: 30),
                _buildProfileOption(
                  icon: Icons.person_outline,
                  title: "My Profile",
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfileSettingsScreen(user: widget.user),
                      ),
                    );
                    if (result == true) {
                      _refreshProfile();
                    }
                  },
                ),
                _buildProfileOption(
                  icon: Icons.work_outline,
                  title: "My Gigs",
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GigsScreen(
                          freelancerUsername: profile['username'],
                          gigIds: List<String>.from(profile['gig_ids'] ?? []),
                        ),
                      ),
                    );

                    if (result == true) {
                      _refreshProfile();
                    }
                  },
                ),
                _buildProfileOption(
                  icon: Icons.monetization_on_outlined,
                  title: "Earnings",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EarningsScreen(ordersHistory: profile['orders_history'] ?? []),
                      ),
                    );
                  },
                ),
                _buildProfileOption(
                  icon: Icons.star_border,
                  title: "Reviews",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewsScreen(
                          ordersHistory: profile['orders_history'] ?? [],
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String username, String imageUrl, int earnings) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(imageUrl),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Balance: \$$earnings",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildProfileOption({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 28),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
      onTap: onTap,
    );
  }
}