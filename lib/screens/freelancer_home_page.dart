import 'package:flutter/material.dart';
import 'dashboard_screen.dart'; 
import 'messages_screen.dart';   
import 'profile_screen.dart';    

class FreelancerHomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  const FreelancerHomePage({super.key, required this.user});

  @override
  State<FreelancerHomePage> createState() => _FreelancerHomePageState();
}

class _FreelancerHomePageState extends State<FreelancerHomePage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;
  final GlobalKey<MessagesScreenState> _messagesScreenKey = GlobalKey<MessagesScreenState>();

  @override
  void initState() {
    super.initState();
    _pages = [
      DashboardScreen(username: widget.user['username']),
      // --- Assign the key to the MessagesScreen instance ---
      MessagesScreen(key: _messagesScreenKey, username: widget.user['username'], currentUserType: 'Freelancer'),
      ProfileScreen(user: widget.user),
    ];
  }

  void _onItemTapped(int index) {
    // --- NEW: If the user taps the messages tab, trigger a refresh ---
    if (index == 1) {
      _messagesScreenKey.currentState?.refreshChats();
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.grey[900],
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mail_outline),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}