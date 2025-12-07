import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'create_edit_gig_screen.dart';
import 'gig_display_page.dart';

class GigsScreen extends StatefulWidget {
  final String freelancerUsername;
  final List<String> gigIds;
  
  
  const GigsScreen({super.key, required this.freelancerUsername, required this.gigIds});

  @override
  State<GigsScreen> createState() => _GigsScreenState();
}

class _GigsScreenState extends State<GigsScreen> {
  late List<String> _currentGigIds;
  late Future<List<dynamic>> _gigsFuture;
  bool _didDataChange = false;

  @override
  void initState() {
    super.initState();
    _currentGigIds = List.from(widget.gigIds);
    _loadGigs();
  }

  Future<void> _loadGigs() async {
    setState(() {
      _gigsFuture = JsonService.getGigsForFreelancer(_currentGigIds);
    });
  }

  void _navigateToCreateEditScreen({Map<String, dynamic>? gig}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateEditGigScreen(
          freelancerUsername: widget.freelancerUsername,
          gig: gig,
        ),
      ),
    );

    if (result == true) {
      _didDataChange = true;
      final updatedProfile = await JsonService.getFreelancerProfile(widget.freelancerUsername);
      if (updatedProfile != null) {
        setState(() {
          _currentGigIds = List<String>.from(updatedProfile['gig_ids'] ?? []);
        });
        _loadGigs();
      }
    }
  }

  void _deleteGig(String gigId) async {
    _didDataChange = true;
    setState(() {
      _currentGigIds.remove(gigId);
    });
    await JsonService.deleteGig(gigId, widget.freelancerUsername);
    _loadGigs();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gig deleted successfully.'), backgroundColor: Colors.green));
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _didDataChange);
        return false;
      },
      child: Scaffold(
        
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context, _didDataChange),
        ),
        title: const Text("My Gigs", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => _navigateToCreateEditScreen(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadGigs,
        backgroundColor: Colors.grey[800],
        color: Colors.blueAccent,
        child: FutureBuilder<List<dynamic>>(
          future: _gigsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: ListView(
                  children: const [
                    SizedBox(height: 100),
                    Center(
                      child: Text(
                        "You haven't created any gigs yet.",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              );
            }
            final gigs = snapshot.data!;
            return ListView.builder(
              itemCount: gigs.length,
              itemBuilder: (context, index) {
                final gig = gigs[index];
                return _buildGigCard(gig);
              },
            );
          },
        ),
      ),
    )
    );
  }

  Widget _buildGigCard(Map<String, dynamic> gig) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GigDisplayPage(
              gig: gig,
              currentUserType: 'Freelancer',
              currentUsername: widget.freelancerUsername,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.grey[900],
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  gig['image_url'],
                  width: 80,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gig['title'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis,),
                    const SizedBox(height: 4),
                    Text(
                      "\$${gig['min_price']} - \$${gig['max_price']}",
                      style: const TextStyle(color: Colors.green, fontSize: 14),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white70),
                color: Colors.grey[800],
                onSelected: (value) {
                  if (value == 'edit') {
                    _navigateToCreateEditScreen(gig: gig);
                  } else if (value == 'delete') {
                    _deleteGig(gig['id']);
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem<String>(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.white))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}