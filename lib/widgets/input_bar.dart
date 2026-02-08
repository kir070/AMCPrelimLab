import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class InputBar extends StatefulWidget {
  final Function(String) onSendMessage;

  const InputBar({Key? key, required this.onSendMessage}) : super(key: key);

  @override
  _InputBarState createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  final _textController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      // 1. Stop listening immediately to prevent onResult from firing again
      if (_isListening) {
        _speech.stop();
        setState(() => _isListening = false);
      }
      
      // 2. Clear the controller immediately
      _textController.clear();
      
      // 3. Send the message
      widget.onSendMessage(text);
    }
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
             if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (val) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            // Only update if we are still supposed to be listening
            if (mounted && _isListening) {
              setState(() {
                _textController.text = val.recognizedWords;
                _textController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _textController.text.length),
                );
              });
            }
          },
        );
      }
    } else {
      if (mounted) setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      color: Colors.transparent,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[600]),
                  filled: true,
                  fillColor: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white,
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  prefixIcon: IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: _isListening ? Colors.red : (isDarkMode ? Colors.white70 : Colors.grey[600]),
                    ),
                    onPressed: _listen,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: isDarkMode ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
                  ),
                   enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: isDarkMode ? BorderSide.none : BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                     borderSide: isDarkMode ? BorderSide(color: Colors.cyanAccent, width: 2) : BorderSide(color: theme.primaryColor, width: 2),
                  ),
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
            SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.send, color: isDarkMode ? Colors.cyanAccent : theme.primaryColor),
              onPressed: _handleSend,
            ),
          ],
        ),
      ),
    );
  }
}
