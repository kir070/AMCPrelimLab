import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/expertise.dart';
import '../screens/chat_screen.dart';
import '../services/theme_provider.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final Stream<QuerySnapshot> _chatsStream;
  final String? _userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    if (_userId != null) {
      _chatsStream = FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('chats')
          .orderBy('lastActivity', descending: true)
          .snapshots();
    }
  }

  IconData _getIconForExpertise(String expertiseName) {
    switch (expertiseName) {
      case 'chef': return Icons.restaurant_menu;
      case 'veterinarian': return Icons.pets;
      case 'mathEducator': return Icons.calculate;
      case 'psychology': return Icons.psychology;
      case 'librarian': return Icons.local_library;
      default: return Icons.chat;
    }
  }

  Future<void> _deleteChat(String chatId) async {
    if (_userId == null) return;

    try {
      final chatRef = FirebaseFirestore.instance
          .collection('users')
          .doc(_userId)
          .collection('chats')
          .doc(chatId);

      // Delete messages subcollection
      final messages = await chatRef.collection('messages').get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // Delete the chat document
      await chatRef.delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chat deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete chat: $e')),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmation(String chatId) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Chat?'),
        content: Text('Are you sure you want to delete this conversation? This action cannot be undone.'),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.of(context).pop();
              _deleteChat(chatId);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final isDarkMode = themeNotifier.getTheme() == darkTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Conversation History', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDarkMode ? Colors.white : Colors.black87),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode ? LinearGradient(colors: [Color(0xFF2C3E50), Color(0xFF4CA1AF)], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
          color: isDarkMode ? null : Color(0xFFF0F2F5),
        ),
        child: _userId == null
            ? Center(child: Text('You need to be logged in to see history.'))
            : StreamBuilder<QuerySnapshot>(
                stream: _chatsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Something went wrong'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No conversation history yet.',
                        style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[600]),
                      ),
                    );
                  }

                  return ListView(
                    padding: EdgeInsets.all(10),
                    children: snapshot.data!.docs.map((DocumentSnapshot document) {
                      final chatData = document.data() as Map<String, dynamic>;
                      final expertiseName = chatData['expertise'] as String;
                      final title = chatData['title'] as String? ?? 'Untitled Chat';
                      final icon = _getIconForExpertise(expertiseName);

                      return Container(
                        margin: EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                           color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white,
                           borderRadius: BorderRadius.circular(15),
                           boxShadow: isDarkMode ? [] : [
                              BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 3)
                           ]
                        ),
                        child: ListTile(
                          leading: Icon(icon, color: isDarkMode ? Colors.cyanAccent : Theme.of(context).primaryColor, size: 30),
                          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDarkMode ? Colors.white : Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis,),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: Colors.redAccent.withOpacity(0.7), size: 20),
                                onPressed: () => _showDeleteConfirmation(document.id),
                              ),
                              Icon(Icons.arrow_forward_ios, size: 14, color: isDarkMode ? Colors.white70 : Colors.grey[400]),
                            ],
                          ),
                          onTap: () {
                             Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => ChatScreen.fromHistory(chatId: document.id)),
                             );
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
      ),
    );
  }
}
