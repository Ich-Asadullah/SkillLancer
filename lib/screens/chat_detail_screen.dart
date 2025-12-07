import 'package:flutter/material.dart';
import '../services/json_service.dart';
import '../widgets/custom_textfield.dart';

class ChatDetailScreen extends StatefulWidget {
  final Map<String, dynamic> chatData;
  final String currentUsername;
  final String currentUserType; 

  const ChatDetailScreen({
    super.key,
    required this.chatData,
    required this.currentUsername,
    required this.currentUserType,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<dynamic> _messages;
  late String _otherParticipantUsername;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.chatData['messages']);

    List<dynamic> participants = widget.chatData['participants'];
    _otherParticipantUsername = participants.firstWhere(
      (p) => p != widget.currentUsername,
      orElse: () => "Unknown User",
    );
  }
  
  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showCompleteOrderDialog() {
    final amountController = TextEditingController();
    final reviewController = TextEditingController();
    int rating = 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text("Complete Order", style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    
                    CustomTextField(controller: amountController, hintText: "Amount Paid (\$)", icon: Icons.attach_money, keyboardType: TextInputType.number),
                    const SizedBox(height: 20),
                    Text("Provide a Rating", style: TextStyle(color: Colors.grey[400])),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(index < rating ? Icons.star : Icons.star_border, color: Colors.amber),
                          onPressed: () => setDialogState(() => rating = index + 1),
                        );
                      }),
                    ),
                    CustomTextField(controller: reviewController, hintText: "Add a Review (Optional)", icon: Icons.rate_review),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                TextButton(
                  onPressed: () {
                    if (amountController.text.isEmpty || rating == 0) return;

                    final newOrder = {
                      "client_name": widget.currentUsername,
                      "amount": int.parse(amountController.text),
                      "date": DateTime.now().toIso8601String(),
                      "rating": rating,
                      "review": reviewController.text,
                    };
                  
                    JsonService.saveCompletedOrder(
                      _otherParticipantUsername, 
                      widget.currentUsername,
                      newOrder
                    );
                    
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order completed and saved!'), backgroundColor: Colors.green));
                  },
                  child: const Text("Submit", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = {
      'sender': widget.currentUsername, 
      'text': _messageController.text.trim(),
      'timestamp': DateTime.now().toIso8601String(),
    };

    setState(() {
      _messages.add(newMessage);
    });

    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(_scrollController.hasClients){
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });

    await JsonService.saveNewMessage(widget.chatData['chat_id'], newMessage);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        Navigator.pop(context, true);
        return Future.value(false);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.grey.shade900,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context, true),
          ),
          title: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blueAccent,
                 
                child: Text(
                  _otherParticipantUsername.isNotEmpty ? _otherParticipantUsername[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              
              Text(_otherParticipantUsername, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(10.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  if (message['type'] == 'order') {
                    return _buildOrderBubble(message['data']);
                  } else {
                    final bool isMe = message['sender'] == widget.currentUsername;
                    return _buildMessageBubble(isMe, message['text']);
                  }
                },
              ),
            ),
            _buildMessageComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(bool isMe, String text) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
            color: isMe ? Colors.blueAccent : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(20),
          ),
            child: Text(text, style: const TextStyle(color: Colors.white)),
          ),
      ],
      );
    }

  Widget _buildOrderBubble(Map<String, dynamic> orderData) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 20),
              SizedBox(width: 8),
              Text("Order Completed", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white24, height: 20),
          Text("Amount: \$${orderData['amount']}", style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text("Rating: ", style: TextStyle(color: Colors.white)),
              ...List.generate(5, (i) => Icon(i < orderData['rating'] ? Icons.star : Icons.star_border, color: Colors.amber, size: 16)),
            ],
          ),
          if ((orderData['review'] ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text("Review: \"${orderData['review']}\"", style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
          ]
        ],
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      color: Colors.grey.shade900,
      child: SafeArea(
        child: Row(
          children: [
            if (widget.currentUserType == 'Client')
              IconButton(
                icon: const Icon(Icons.attach_money, color: Colors.green),
                onPressed: _showCompleteOrderDialog,
              ),
            Expanded(
              child: TextField(
                controller: _messageController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  filled: true,
                  fillColor: Colors.grey.shade800,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.blueAccent),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}