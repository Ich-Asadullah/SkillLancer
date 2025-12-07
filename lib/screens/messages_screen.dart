import 'package:flutter/material.dart';
import '../services/json_service.dart';
import 'chat_detail_screen.dart'; 
import 'package:intl/intl.dart';

class MessagesScreen extends StatefulWidget {
  final String username;
  final String currentUserType;
  const MessagesScreen({super.key, required this.username, required this.currentUserType});

  @override
  State<MessagesScreen> createState() => MessagesScreenState();
}

class MessagesScreenState extends State<MessagesScreen> {
  Future<List<dynamic>>? _chatsFuture;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  void _loadChats() {
    setState(() {
       _chatsFuture = _getChats();
    });
  }

  void refreshChats() async {
    final profile = widget.currentUserType == 'Client'
        ? await JsonService.getClientProfile(widget.username)
        : await JsonService.getFreelancerProfile(widget.username);
    
    if (profile != null && profile['chat_ids'] != null) {
      setState(() {
        _chatsFuture = JsonService.getChatsForUser(profile['chat_ids']);
      });
    }
  }

  String _formatTimestamp(String iso8601String) {
    final messageDate = DateTime.parse(iso8601String);
    final now = DateTime.now();
    if (DateUtils.isSameDay(messageDate, now)) {
      return DateFormat.jm().format(messageDate); 
    } else if (DateUtils.isSameDay(messageDate, now.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM dd').format(messageDate);
    }
  }

  Future<List<dynamic>> _getChats() async {
    final profile = await JsonService.getFreelancerProfile(widget.username);
    if (profile != null && profile['chats'] != null) {
      List<dynamic> chats = List.from(profile['chats']);
      chats.sort((a, b) {
        DateTime timeA = DateTime.parse(a['messages'].last['timestamp']);
        DateTime timeB = DateTime.parse(b['messages'].last['timestamp']);
        return timeB.compareTo(timeA);
      });
      return chats;
    }
    return [];
  }

  Color _getColorForUsername(String username) {
    final hash = username.hashCode;
    final r = (hash & 0xFF0000) >> 16;
    final g = (hash & 0x00FF00) >> 8;
    final b = hash & 0x0000FF;
    return Color.fromRGBO(r, g, b, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Inbox', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => refreshChats(),
        child: FutureBuilder<List<dynamic>>(
          future: _chatsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("You have no messages yet.", style: TextStyle(color: Colors.white70)));
            }

            final chats = snapshot.data!;
            chats.sort((a, b) {
              if (a['messages'].isEmpty) return 1;
              if (b['messages'].isEmpty) return -1;
              DateTime timeA = DateTime.parse(a['messages'].last['timestamp']);
              DateTime timeB = DateTime.parse(b['messages'].last['timestamp']);
              return timeB.compareTo(timeA);
            });

            return ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                final List<dynamic> participants = chat['participants'];
                final otherParticipant = participants.firstWhere((p) => p != widget.username, orElse: () => "Unknown");
                final lastMessage = chat['messages'].isNotEmpty ? chat['messages'].last : null;

                return ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: _getColorForUsername(otherParticipant),
                    child: Text(
                      otherParticipant.isNotEmpty ? otherParticipant[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(otherParticipant, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    lastMessage != null ? (lastMessage['type'] == 'order' ? 'Order Completed' : lastMessage['text']) : 'No messages yet',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Text(
                    lastMessage != null ? _formatTimestamp(lastMessage['timestamp']) : '',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  onTap: () async {
                     final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatDetailScreen(
                          chatData: chat,
                          currentUsername: widget.username,
                          currentUserType: widget.currentUserType,
                        ),
                      ),
                    );
                    if (result == true) {
                      refreshChats();
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}