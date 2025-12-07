import 'package:flutter/material.dart';
import '../services/json_service.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<Map<String, dynamic>?>? _freelancerProfile;

  @override
  void initState() {
    super.initState();
    _freelancerProfile = JsonService.getFreelancerProfile(widget.username);
  }

  double _calculateAverageRating(List<dynamic> ordersHistory) {
    if (ordersHistory.isEmpty) {
      return 0.0;
    }
    double totalRating = 0;
    for (var order in ordersHistory) {
      totalRating += (order['rating'] ?? 0);
    }
    return totalRating / ordersHistory.length;
  }

  Map<String, dynamic> _calculateClickStats(List<dynamic> dailyClicksData) {
    final today = DateUtils.dateOnly(DateTime.now());
    int last7DaysClicks = 0;
    int previous7DaysClicks = 0;

    for (var clickData in dailyClicksData) {
      final date = DateTime.parse(clickData['date']);
      final differenceInDays = today.difference(date).inDays;

      if (differenceInDays >= 0 && differenceInDays < 7) {
        last7DaysClicks += (clickData['clicks'] as int);
      } else if (differenceInDays >= 7 && differenceInDays < 14) {
        previous7DaysClicks += (clickData['clicks'] as int);
      }
    }

    bool? trend;  
    if (last7DaysClicks > previous7DaysClicks) {
      trend = true;
    } else if (last7DaysClicks < previous7DaysClicks) {
      trend = false;
    }

    return {
      'total': last7DaysClicks,
      'trend': trend,
    };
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
            if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Could not load profile data.", style: TextStyle(color: Colors.white)));
            }

            final profile = snapshot.data!;
            final earnings = profile['earnings'];
            final clickStats = _calculateClickStats(profile['daily_clicks'] ?? []);
            final averageRating = _calculateAverageRating(profile['orders_history'] ?? []);

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              children: [
                _buildHeader(profile['username']),
                const SizedBox(height: 24),
                _buildStatsGrid(profile, averageRating),
                const SizedBox(height: 24),
                _buildSectionHeader("Earnings", "Details"),
                const SizedBox(height: 12),
                _buildEarningsCard(earnings),
                const SizedBox(height: 24),
                _buildClickStatsCard(clickStats),

              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(String username) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hi $username,", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 22)),
            const Text("Welcome back", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=a042581f4e29026704d'), // Dummy pic
            ),
            Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
                border: Border.all(color: Colors.black, width: 2),
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> profile, double averageRating) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: _buildStatItem("My level", profile['level'] ?? 'N/A', icon: Icons.hexagon_outlined)),
                const VerticalDivider(color: Colors.white24, thickness: 1),
                Expanded(child: _buildStatItem("Success score", "-", value: (profile['success_score'] ?? 0) / 100)),
              ],
            ),
          ),
          const Divider(color: Colors.white24, thickness: 1),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: _buildStatItem("Rating", averageRating.toStringAsFixed(1), value: averageRating / 5)),
                const VerticalDivider(color: Colors.white24, thickness: 1),
                Expanded(child: _buildStatItem("Response rate", "${profile['response_rate'] ?? 100}%", value: (profile['response_rate'] ?? 100) / 100, progressColor: Colors.green)),
              ],
            ),
          ),
          const Divider(color: Colors.white24, thickness: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
            child: Column(
              children: [
                _buildCompactStat("Orders", "${profile['orders'] ?? 0} / ${profile['total_orders_goal'] ?? 5}"),
                const SizedBox(height: 8),
                _buildCompactStat("Unique clients", "${profile['unique_clients'] ?? 0} / ${profile['total_clients_goal'] ?? 3}"),
                const SizedBox(height: 8),
                _buildCompactStat("Earnings", "\$${profile['earnings'] ?? 0} / \$${profile['total_earnings_goal'] ?? 400}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String display, {double value = 0.0, Color progressColor = Colors.blueAccent, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          if (icon != null) ...[
             Icon(icon, color: Colors.white, size: 30),
             const SizedBox(height: 4),
          ],
          Text(display, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.grey.shade700,
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            minHeight: 5,
            borderRadius: BorderRadius.circular(5),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStat(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String actionText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(actionText, style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildEarningsCard(int earnings) {
     return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Total Earnings", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 4),
          Text("\$$earnings", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildClickStatsCard(Map<String, dynamic> clickStats) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Last 7 days", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Statistics", style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 16),
          _buildStatRow("Clicks", clickStats['total'], trend: clickStats['trend']),
        ],
      ),
    );
  }

  Widget _buildStatRow(String title, int value, {bool? trend}) {
    IconData iconData;
    Color iconColor;

    if (trend == true) {
      iconData = Icons.arrow_upward;
      iconColor = Colors.green;
    } else if (trend == false) {
      iconData = Icons.arrow_downward;
      iconColor = Colors.red;
    } else {
      iconData = Icons.horizontal_rule;
      iconColor = Colors.grey;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        Row(
          children: [
            Text(value.toString(), style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(width: 8),
            Icon(iconData, color: iconColor, size: 18)
          ],
        )
      ],
    );
  }

}