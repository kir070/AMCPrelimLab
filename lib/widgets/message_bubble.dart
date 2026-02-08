import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../services/language_provider.dart';

class MessageBubble extends StatefulWidget {
  final ChatMessage message;

  const MessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  String _getLanguageCode(String language) {
    switch (language) {
      case 'Spanish':
        return 'es-ES';
      case 'French':
        return 'fr-FR';
      case 'German':
        return 'de-DE';
      case 'Filipino':
        return 'fil-PH';
      case 'Japanese':
        return 'ja-JP';
      case 'Korean':
        return 'ko-KR';
      case 'English':
      default:
        return 'en-US';
    }
  }

  Future<void> _speak() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
    } else {
      final language = Provider.of<LanguageProvider>(context, listen: false).selectedLanguage;
      final languageCode = _getLanguageCode(language);

      setState(() => _isSpeaking = true);
      await _flutterTts.setLanguage(languageCode);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.speak(widget.message.text);
      _flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() => _isSpeaking = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUserMessage = widget.message.role == 'user';
    final isDarkMode = theme.brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: isUserMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isUserMessage)
          IconButton(
            icon: Icon(
              _isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
              size: 20,
            ),
            onPressed: _speak,
          ),
        Container(
          decoration: BoxDecoration(
            color: isUserMessage 
              ? (isDarkMode ? Colors.black.withOpacity(0.2) : theme.primaryColor)
              : (isDarkMode ? Colors.white.withOpacity(0.2) : Colors.grey.shade200),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: isUserMessage ? Radius.circular(20) : Radius.circular(0),
              bottomRight: isUserMessage ? Radius.circular(0) : Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 18),
          margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
          child: Text(
            widget.message.text,
            style: TextStyle(
              color: isUserMessage 
                ? (isDarkMode ? Colors.white : Colors.white) 
                : (isDarkMode ? Colors.white : Colors.black87),
              fontSize: 16
            ),
          ),
        ),
        if (isUserMessage)
          IconButton(
            icon: Icon(
              _isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
              size: 20,
            ),
            onPressed: _speak,
          ),
      ],
    );
  }
}
