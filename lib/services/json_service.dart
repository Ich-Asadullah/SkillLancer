import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class JsonService {

  static Future<File> _getUserFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/users.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<bool> userExists(String username, String email) async {
    try {
      final file = await _getUserFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return false;
      final List<dynamic> users = jsonDecode(contents);
      for (var user in users) {
        if (user['username'] == username || user['email'] == email) {
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Error checking user existence: $e");
      return false;
    }
  }

  static Future<void> saveUser(Map<String, dynamic> newUser) async {
    try {
      final file = await _getUserFile();
      final contents = await file.readAsString();
      List<dynamic> users = [];
      if (contents.isNotEmpty) {
        users = jsonDecode(contents);
      }
      users.add(newUser);
      await file.writeAsString(jsonEncode(users));
    } catch (e) {
      print("Error saving user: $e");
    }
  }

  static Future<Map<String, dynamic>?> getUser(
    String identifier,
    String password,
    String userType,
  ) async {
    try {
      final file = await _getUserFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return null;
      final List<dynamic> users = jsonDecode(contents);
      for (var user in users) {
        if ((user['username'] == identifier || user['email'] == identifier) &&
            user['password'] == password &&
            user['userType'] == userType) {
          return user;
        }
      }
      return null;
    } catch (e) {
      print("Error reading user: $e");
      return null;
    }
  }

  static Future<File> _getFreelancerFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/freelancers.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<void> createFreelancerProfile(String username) async {
    try {
      final file = await _getFreelancerFile();
      final contents = await file.readAsString();
      List<dynamic> freelancers = [];
      if (contents.isNotEmpty) {
        freelancers = jsonDecode(contents);
      }
      final List<Map<String, dynamic>> dailyClicks = List.generate(15, (i) {
        final date = DateTime.now().subtract(Duration(days: i));
        final clicks = 5 + (i % 5) - (i % 3);
        return {
          'date': date.toIso8601String().substring(0, 10),
          'clicks': clicks > 0 ? clicks : 1,
        };
      }).reversed.toList();

      final newProfile = {
        'username': username,
        'level': 'New',
        'success_score': 0,
        'rating': 0.0,
        'response_rate': 100,
        'orders': 1,
        'total_orders_goal': 5,
        'unique_clients': 1,
        'total_clients_goal': 3,
        'earnings': 320,
        'total_earnings_goal': 400,
        'profile_image_url': 'https://i.pravatar.cc/150?u=$username',
        'daily_clicks': dailyClicks,
        'gig_ids': [],
        'orders_history': [
          {
            "client_name": "Asadullah",
            "amount": 250,
            "date": DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
            "rating": 5,
            "review": "Excellent work, delivered on time and exceeded expectations!"
          },
          {
            "client_name": "Ali",
            "amount": 70,
            "date": DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
            "rating": 4,
            "review": "Good communication and solid results."
          }
        ],
        'chat_ids': []
      };

      freelancers.add(newProfile);
      await file.writeAsString(jsonEncode(freelancers));
    } catch (e) {
      print("Error creating freelancer profile: $e");
    }
  }

  static Future<void> saveCompletedOrder(String freelancerUsername, String clientUsername, Map<String, dynamic> orderData) async {
    try {
      final file = await _getFreelancerFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return;

      List<dynamic> freelancers = jsonDecode(contents);
      int freelancerIndex = freelancers.indexWhere((f) => f['username'] == freelancerUsername);
      
      if (freelancerIndex != -1) {
        freelancers[freelancerIndex]['orders_history'].insert(0, orderData);

        freelancers[freelancerIndex]['earnings'] += orderData['amount'];
      }
      
      await file.writeAsString(jsonEncode(freelancers));


      final clientFile = await _getClientFile();
      List<dynamic> allClients = jsonDecode(await clientFile.readAsString());
      for (var client in allClients) {
        if (client['username'] == clientUsername) {
          client['spent_history'].insert(0, {
            'freelancer_name': freelancerUsername,
            'amount': orderData['amount'],
            'date': orderData['date'],
          });
          break;
        }
      }
      await clientFile.writeAsString(jsonEncode(allClients));

      final chat = await getOrCreateChat(clientUsername, freelancerUsername);
    final orderMessage = {
      'sender': clientUsername,
      'type': 'order',
      'data': orderData,
      'timestamp': DateTime.now().toIso8601String(),
    };
    await saveNewMessage(chat['chat_id'], orderMessage);

    } catch (e) {
      print("Error saving completed order: $e");
    }
  }
  
  static Future<Map<String, dynamic>?> getFreelancerProfile(String username) async {
    try {
      final file = await _getFreelancerFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return null;

      final List<dynamic> freelancers = jsonDecode(contents);
      for (var profile in freelancers) {
        if (profile['username'] == username) {
          return profile;
        }
      }
      return null;
    } catch (e) {
      print("Error fetching freelancer profile: $e");
      return null;
    }
  }

  static Future<File> _getClientFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/clients.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<Map<String, dynamic>?> getClientProfile(String username) async {
    try {
      final file = await _getClientFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return null;
      final List<dynamic> clients = jsonDecode(contents);
      for (var profile in clients) {
        if (profile['username'] == username) {
          return profile;
        }
      }
      return null;
    } catch (e) {
      print("Error fetching client profile: $e");
      return null;
    }
  }

  static Future<void> createClientProfile(String username) async {
    try {
      final file = await _getClientFile();
      final contents = await file.readAsString();
      List<dynamic> clients = [];
      if (contents.isNotEmpty) {
        clients = jsonDecode(contents);
      }
      final newProfile = {
        'username': username,
        'profile_image_url': 'https://i.pravatar.cc/150?u=$username',
        'spent_history': [],
        'chat_ids': []
      };
      clients.add(newProfile);
      await file.writeAsString(jsonEncode(clients));
    } catch (e) {
      print("Error creating client profile: $e");
    }
  }

  static Future<List<dynamic>> getGigsForFreelancer(List<dynamic> gigIds) async {
    if (gigIds.isEmpty) return [];
    try {
      final file = await _getGigsFile();
      final contents = await file.readAsString();
      final List<dynamic> allGigs = jsonDecode(contents);
      
      return allGigs.where((gig) => gigIds.contains(gig['id'])).toList();
    } catch (e) {
      print("Error fetching gigs: $e");
      return [];
    }
  }

  static Future<File> _getGigsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/gigs.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<List<dynamic>> getAllGigs() async {
    try {
      final file = await _getGigsFile();
      final contents = await file.readAsString();
      return contents.isNotEmpty ? jsonDecode(contents) : [];
    } catch (e) {
      print("Error fetching all gigs: $e");
      return [];
    }
  }

  static Future<void> createGig(String freelancerUsername, Map<String, dynamic> gigData) async {
    try {
      final gigsFile = await _getGigsFile();
      List<dynamic> allGigs = jsonDecode(await gigsFile.readAsString());
      
      String uniqueId = DateTime.now().millisecondsSinceEpoch.toString();
      String randomImageUrl = "https://picsum.photos/seed/$uniqueId/400/300";

      gigData['id'] = uniqueId;
      gigData['freelancer_username'] = freelancerUsername;
      gigData['image_url'] = randomImageUrl;
      allGigs.add(gigData);
      await gigsFile.writeAsString(jsonEncode(allGigs));

      final freelancersFile = await _getFreelancerFile();
      List<dynamic> allFreelancers = jsonDecode(await freelancersFile.readAsString());
      
      for (var freelancer in allFreelancers) {
        if (freelancer['username'] == freelancerUsername) {
          freelancer['gig_ids'].add(uniqueId);
          break;
        }
      }
      await freelancersFile.writeAsString(jsonEncode(allFreelancers));

    } catch (e) {
      print("Error creating gig: $e");
    }
  }

  static Future<void> updateGig(Map<String, dynamic> updatedGigData) async {
    try {
      final file = await _getGigsFile();
      List<dynamic> allGigs = jsonDecode(await file.readAsString());

      int gigIndex = allGigs.indexWhere((gig) => gig['id'] == updatedGigData['id']);
      if (gigIndex != -1) {
        allGigs[gigIndex] = updatedGigData;
        await file.writeAsString(jsonEncode(allGigs));
      }
    } catch (e) {
      print("Error updating gig: $e");
    }
  }

  static Future<void> deleteGig(String gigId, String freelancerUsername) async {
    try {
      final gigsFile = await _getGigsFile();
      List<dynamic> allGigs = jsonDecode(await gigsFile.readAsString());
      allGigs.removeWhere((gig) => gig['id'] == gigId);
      await gigsFile.writeAsString(jsonEncode(allGigs));

      final freelancersFile = await _getFreelancerFile();
      List<dynamic> allFreelancers = jsonDecode(await freelancersFile.readAsString());
      for (var freelancer in allFreelancers) {
        if (freelancer['username'] == freelancerUsername) {
          freelancer['gig_ids'].remove(gigId);
          break;
        }
      }
      await freelancersFile.writeAsString(jsonEncode(allFreelancers));
    } catch (e) {
      print("Error deleting gig: $e");
    }
  }

  static Future<bool> isIdentifierTakenByAnotherUser(String identifier, String currentUsername) async {
    try {
      final file = await _getUserFile();
      final contents = await file.readAsString();
      if (contents.isEmpty) return false;
      final List<dynamic> users = jsonDecode(contents);
      for (var user in users) {
        if (user['username'] == currentUsername) continue;
        
        if (user['username'] == identifier || user['email'] == identifier) {
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Error checking for other users: $e");
      return false;
    }
  }

  static Future<void> updateUserEmail(String username, String newEmail) async {
    try {
      final usersFile = await _getUserFile();
      List<dynamic> allUsers = jsonDecode(await usersFile.readAsString());
      for (var user in allUsers) {
        if (user['username'] == username) {
          user['email'] = newEmail;
          break;
        }
      }
      await usersFile.writeAsString(jsonEncode(allUsers));
    } catch (e) {
      print("Error updating user email: $e");
    }
  }

  static Future<bool> changePassword(String username, String oldPassword, String newPassword) async {
    try {
      final file = await _getUserFile();
      List<dynamic> users = jsonDecode(await file.readAsString());
      for (var user in users) {
        if (user['username'] == username) {
          if (user['password'] == oldPassword) {
            user['password'] = newPassword;
            await file.writeAsString(jsonEncode(users));
            return true;
          } else {
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      print("Error changing password: $e");
      return false;
    }
  }

  static Future<File> _getChatsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/chats.json');
    if (!await file.exists()) {
      await file.writeAsString('[]');
    }
    return file;
  }

  static Future<Map<String, dynamic>> getOrCreateChat(String clientUsername, String freelancerUsername) async {
    final chatsFile = await _getChatsFile();
    List<dynamic> allChats = jsonDecode(await chatsFile.readAsString());

    for (var chat in allChats) {
      List<dynamic> participants = chat['participants'];
      if (participants.contains(clientUsername) && participants.contains(freelancerUsername)) {
        return chat;
      }
    }

    String chatId = DateTime.now().millisecondsSinceEpoch.toString();
    final newChat = {
      'chat_id': chatId,
      'participants': [clientUsername, freelancerUsername],
      'messages': [],
    };
    allChats.add(newChat);
    await chatsFile.writeAsString(jsonEncode(allChats));

    await _addChatIdToUserProfile(clientUsername, chatId, _getClientFile);
    await _addChatIdToUserProfile(freelancerUsername, chatId, _getFreelancerFile);

    return newChat;
  }

  static Future<void> _addChatIdToUserProfile(String username, String chatId, Future<File> Function() getFile) async {
    final userFile = await getFile();
    List<dynamic> users = jsonDecode(await userFile.readAsString());
    for (var user in users) {
      if (user['username'] == username) {
        (user['chat_ids'] as List).add(chatId);
        break;
      }
    }
    await userFile.writeAsString(jsonEncode(users));
  }

  static Future<void> saveNewMessage(String chatId, Map<String, dynamic> newMessage) async {
    final chatsFile = await _getChatsFile();
    List<dynamic> allChats = jsonDecode(await chatsFile.readAsString());
    for (var chat in allChats) {
      if (chat['chat_id'] == chatId) {
        chat['messages'].add(newMessage);
        break;
      }
    }
    await chatsFile.writeAsString(jsonEncode(allChats));
  }

  static Future<List<dynamic>> getChatsForUser(List<dynamic> chatIds) async {
    if (chatIds.isEmpty) return [];
    try {
      final file = await _getChatsFile();
      final contents = await file.readAsString();
      final List<dynamic> allChats = jsonDecode(contents);
      
      return allChats.where((chat) => chatIds.contains(chat['chat_id'])).toList();
    } catch (e) {
      print("Error fetching user chats: $e");
      return [];
    }
  }

}

