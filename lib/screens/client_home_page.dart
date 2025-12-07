import 'package:flutter/material.dart';
import 'client_dashboard_screen.dart'; 
import 'messages_screen.dart';
import 'client_profile_screen.dart';

class ClientHomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  const ClientHomePage({super.key, required this.user});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;
  final GlobalKey<MessagesScreenState> _messagesScreenKey = GlobalKey<MessagesScreenState>();

  @override
  void initState() {
    super.initState();
    _pages = [
      ClientDashboardScreen(user: widget.user),
      MessagesScreen(key: _messagesScreenKey, username: widget.user['username'], currentUserType: 'Client'),
      ClientProfileScreen(user: widget.user),
    ];
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      _messagesScreenKey.currentState?.refreshChats();
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.grey[900],
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.mail_outline), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}