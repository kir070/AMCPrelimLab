import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../services/gemini_service.dart';
import '../models/expertise.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../services/theme_provider.dart';
import '../services/language_provider.dart';
import './home_screen.dart';

class ChatScreen extends StatefulWidget {
  final Expertise? initialExpertise;
  final String? chatId;

  const ChatScreen.newSession({super.key, required this.initialExpertise}) : chatId = null;
  const ChatScreen.fromHistory({super.key, required this.chatId}) : initialExpertise = null;

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isLoading = false;
  String _userName = 'User';

  String? _currentChatId;
  Expertise? _currentExpertise;

  @override
  void initState() {
    super.initState();
    _loadUserName();

    if (widget.chatId != null) {
      _currentChatId = widget.chatId;
      _loadExistingChat();
    } else {
      _currentExpertise = widget.initialExpertise;
    }
  }

  void _loadExistingChat() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || _currentChatId == null) return;

    final chatDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('chats')
        .doc(_currentChatId)
        .get();

    if (chatDoc.exists) {
      final chatData = chatDoc.data()!;
      final expertiseName = chatData['expertise'] as String?;
      if (expertiseName == null) return;

      final historySnapshot = await chatDoc.reference.collection('messages').orderBy('timeStamp').get();
      final history = historySnapshot.docs.map((doc) => ChatMessage.fromMap(doc.data())).toList();

      setState(() {
        _currentExpertise = Expertise.values.firstWhere((e) => e.name == expertiseName);
        _messages.clear();
        _messages.addAll(history);
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadUserName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      final email = user.email!;
      final namePart = email.split('@')[0];
      _userName = namePart[0].toUpperCase() + namePart.substring(1);
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getAppBarTitle() {
    if (_currentExpertise == null) return "Loading Chat...";
    switch (_currentExpertise!) {
      case Expertise.chef: return 'Chef AI';
      case Expertise.veterinarian: return 'Veterinarian AI';
      case Expertise.mathEducator: return 'Math Educator AI';
      case Expertise.psychology: return 'Psychology AI';
      case Expertise.librarian: return 'Librarian AI';
    }
  }

  Future<void> _sendMessage(String text) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || _currentExpertise == null) return;

    final language = Provider.of<LanguageProvider>(context, listen: false).selectedLanguage;

    CollectionReference messagesRef;

    if (_currentChatId == null) {
      final newChatDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('chats')
          .add({
            'expertise': _currentExpertise!.name,
            'title': text.length > 30 ? text.substring(0, 30) + '...' : text,
            'lastActivity': FieldValue.serverTimestamp(),
          });
      
      setState(() {
        _currentChatId = newChatDoc.id;
      });
      messagesRef = newChatDoc.collection('messages');
    } else {
       messagesRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('chats')
          .doc(_currentChatId)
          .collection('messages');
    }

    final userMessage = ChatMessage(role: 'user', text: text);
     setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });
    _scrollToBottom();
    await messagesRef.add(userMessage.toMap());
    
    try {
      final response = await GeminiService.sendMultiTurnMessage(
        _messages.toList(),
        text,
        _currentExpertise!,
        language,
      );
      final aiMessage = ChatMessage(role: 'assistant', text: response);
      setState(() => _messages.add(aiMessage));
      await messagesRef.add(aiMessage.toMap());

    } catch (e) {
      final errorMessage = ChatMessage(role: 'assistant', text: 'Error: ${e.toString()}');
      setState(() => _messages.add(errorMessage));
      await messagesRef.add(errorMessage.toMap());
    } finally {
       setState(() => _isLoading = false);
       _scrollToBottom();
    }
  }

  Future<void> _deleteChat(String chatId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      final chatRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('chats')
          .doc(chatId);

      // Delete messages subcollection
      final messages = await chatRef.collection('messages').get();
      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // Delete the chat document
      await chatRef.delete();

      if (chatId == _currentChatId) {
        // If current chat is deleted, go back to new session or home
        if (mounted) {
           Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ChatScreen.newSession(initialExpertise: _currentExpertise!),
            ),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chat deleted successfully', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete chat: $e', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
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
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      drawer: _buildChatHistoryDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode ? LinearGradient(colors: [Color(0xFF2C3E50), Color(0xFF4CA1AF)], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
          color: isDarkMode ? null : Color(0xFFF0F2F5),
        ),
        child: Column(
          children: [
            AppBar(
              title: Text(_getAppBarTitle(), style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData(color: isDarkMode ? Colors.white : Colors.black87),
              actions: [
                IconButton(
                  icon: Icon(Icons.home_outlined),
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  tooltip: 'Go to Home',
                ),
              ],
            ),
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Text(
                        'How can I help you, $_userName?',
                        style: TextStyle(fontSize: 18, color: isDarkMode ? Colors.white70 : Colors.grey[700]),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(vertical: 10),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return MessageBubble(message: _messages[index]);
                      },
                    ),
            ),
            if (_isLoading) const TypingIndicator(),
            InputBar(onSendMessage: _sendMessage),
          ],
        ),
      ),
    );
  }

  Widget _buildChatHistoryDrawer() {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_currentExpertise == null) {
      return Drawer(child: Center(child: Text("No history available.")));
    }

    return Drawer(
       backgroundColor: isDarkMode ? Color(0xFF2C3E50) : Colors.white,
      child: Column(
        children: [
          DrawerHeader(
             decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
            ),
            child: Center(
              child: Text('${_getAppBarTitle()} History', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black87)),
            ),
          ),
          ListTile(
            leading: Icon(Icons.add_circle_outline, color: isDarkMode ? Colors.white70 : Colors.grey[700]),
            title: Text('Start New Chat', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
            onTap: () {
              Navigator.of(context).pop(); // Close drawer
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => ChatScreen.newSession(initialExpertise: _currentExpertise!),
                ),
              );
            },
          ),
          Divider(color: isDarkMode ? Colors.white24 : Colors.grey[300]),
          Expanded(
            child: userId == null
              ? Center(child: Text('Please log in.'))
              : StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(userId)
                      .collection('chats')
                      .where('expertise', isEqualTo: _currentExpertise!.name)
                      .orderBy('lastActivity', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Please click the link in the debug console to create a Firestore index.', textAlign: TextAlign.center, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[600])));
                    }
                    if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                    return ListView(padding: EdgeInsets.zero, children: snapshot.data!.docs.map((doc) {
                      final chatData = doc.data() as Map<String, dynamic>;
                      final title = chatData['title'] as String? ?? 'Untitled Chat';
                      final icon = _getIconForExpertise(_currentExpertise!.name);

                      return ListTile(
                        leading: Icon(icon, color: isDarkMode ? Colors.cyanAccent : Theme.of(context).primaryColor),
                        title: Text(title, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis,),
                        trailing: IconButton(
                          icon: Icon(Icons.delete_outline, color: Colors.redAccent.withOpacity(0.7), size: 20),
                          onPressed: () => _showDeleteConfirmation(doc.id),
                        ),
                        onTap: () {
                           Navigator.of(context).pop();
                           Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChatScreen.fromHistory(chatId: doc.id)));
                        },
                      );
                    }).toList());
                  },
                ),
          ),
        ],
      ),
    );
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
}
