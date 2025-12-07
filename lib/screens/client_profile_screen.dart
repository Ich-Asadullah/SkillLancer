import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'profile_settings_screen.dart';
import 'spent_history_screen.dart';

class ClientProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const ClientProfileScreen({super.key, required this.user});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  late Future<Map<String, dynamic>?> _clientProfileFuture;

  @override
  void initState() {
    super.initState();
    _refreshProfile();
  }

  void _refreshProfile() {
    setState(() {
      _clientProfileFuture = JsonService.getClientProfile(widget.user['username']);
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
              return const Center(child: Text("Could not load profile.", style: TextStyle(color: Colors.white)));
            }
            final profile = snapshot.data!;
            return ListView(
              children: [
                _buildProfileHeader(
                  profile['username'],
                  profile['profile_image_url'],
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
                  icon: Icons.monetization_on_outlined,
                  title: "Spending History",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SpentHistoryScreen(spentHistory: profile['spent_history'] ?? []),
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

  Widget _buildProfileHeader(String username, String imageUrl) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(imageUrl),
            backgroundColor: Colors.grey[800],
          ),
          const SizedBox(width: 20),
          Text(
            username,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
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