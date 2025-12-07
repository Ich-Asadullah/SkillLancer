import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'gig_display_page.dart';

class AllGigsScreen extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  const AllGigsScreen({super.key, required this.currentUser});

  @override
  State<AllGigsScreen> createState() => _AllGigsScreenState();
}

class _AllGigsScreenState extends State<AllGigsScreen> {
  List<dynamic> _allGigs = [];
  List<dynamic> _filteredGigs = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGigs();
    _searchController.addListener(_filterGigs);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterGigs);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGigs() async {
    final gigs = await JsonService.getAllGigs();
    setState(() {
      _allGigs = gigs;
      _filteredGigs = gigs;
    });
  }

  void _filterGigs() {
    final query = _searchController.text.toLowerCase().trim();
    if (query.isEmpty) {
      setState(() => _filteredGigs = _allGigs);
      return;
    }
    setState(() {
      _filteredGigs = _allGigs.where((gig) {
        final title = (gig['title'] ?? '').toLowerCase();
        final description = (gig['description'] ?? '').toLowerCase();
        final keywords = (gig['keywords'] as List<dynamic>).join(' ').toLowerCase();
        return title.contains(query) || description.contains(query) || keywords.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Explore Services", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by keyword, title...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _filteredGigs.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? "Loading services..."
                          : "No services found for your search.",
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadGigs,
                    child: ListView.builder(
                      itemCount: _filteredGigs.length,
                      itemBuilder: (context, index) {
                        final gig = _filteredGigs[index];
                        return _GigListCard(
                          gig: gig,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GigDisplayPage(
                                gig: gig,
                                currentUserType: 'Client',
                                currentUsername: widget.currentUser['username'], // <-- Added this line
                              ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// A dedicated widget for the vertical gig list cards
class _GigListCard extends StatelessWidget {
  final Map<String, dynamic> gig;
  final VoidCallback onTap;
  const _GigListCard({required this.gig, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
                  width: 100,
                  height: 75,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 100,
                    height: 75,
                    color: Colors.grey.shade800,
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gig['title'],
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "by ${gig['freelancer_username']}",
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Starts at \$${gig['min_price']}",
                      style: const TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}