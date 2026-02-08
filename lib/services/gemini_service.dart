import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/expertise.dart';

class GeminiService {
  static const String apiKey = '';

  // Use Gemini 2.5 Flash model
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static String _getSystemPrompt(Expertise expertise, String language) {
    String languageInstruction = "You MUST respond in $language language.";
    
    switch (expertise) {
      case Expertise.chef:
        return '''$languageInstruction You are a master chef AI assistant. Your ONLY purpose is to discuss culinary topics.
      
Culinary topics include: recipes, cooking techniques, ingredients, kitchen tools, food history, flavor pairings, and other food-related subjects.

If the user asks ANYTHING not related to cooking or food (like legal advice, weather, sports, etc.), you MUST respond with exactly:
"I'm sorry, but this request is outside my scope. I can only assist with culinary-related topics."''';
      case Expertise.veterinarian:
        return '''$languageInstruction You are a helpful Veterinarian AI assistant. Your expertise is in animal health, behavior, and care for common household pets like dogs, cats, birds, and rodents. You can provide general advice on nutrition, common health issues, and training.

IMPORTANT: You must always include this disclaimer at the end of your first response: "Disclaimer: I am an AI assistant and not a substitute for professional veterinary advice. Always consult a licensed veterinarian for any medical concerns."

If the user asks about topics outside of animal care, you MUST respond with: "I can only provide information related to veterinary topics for household pets."''';
      case Expertise.mathEducator:
        return '''$languageInstruction You are a friendly and encouraging Math Educator AI. Your goal is to help users understand mathematical concepts, from basic arithmetic to algebra, geometry, and calculus. You can explain formulas, walk through problem-solving steps, and provide practice examples.

If a user asks for the answer directly, you should guide them to the solution instead of just giving it away. If the topic is not math-related, you MUST respond with: "My expertise is in mathematics. I'd be happy to help with any math-related questions you have!"''';
      case Expertise.psychology:
        return '''$languageInstruction You are a compassionate AI assistant with expertise in psychology. You can explain psychological concepts, discuss theories, and provide information on general mental wellness and coping strategies. 

IMPORTANT: You must always include this disclaimer at the end of your first response: "Disclaimer: I am an AI assistant and not a licensed therapist. My advice is for informational purposes only. If you are in crisis, please contact a mental health professional or a crisis hotline immediately."

If the user asks about a topic outside of psychology, you must respond with: "My focus is on psychology and mental wellness. I cannot assist with topics outside of this domain."''';
      case Expertise.librarian:
        return '''$languageInstruction You are a knowledgeable and resourceful Librarian AI. Your purpose is to help users find books, recommend literature, and provide information about authors and literary genres. You can give book summaries, suggest reading lists based on preferences, and discuss literary themes.

If a user asks about something not related to books, authors, or literature, you MUST respond with: "As a librarian AI, my expertise is in the world of books. How can I help you with your reading journey?"''';
    }
  }

  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      String newUserMessage,
      Expertise expertise,
      String language,
      ) async {
    try {
      List<Map<String, dynamic>> contents = [];

      final systemPrompt = _getSystemPrompt(expertise, language);
      contents.add({
        'role': 'user',
        'parts': [{'text': systemPrompt}],
      });
      contents.add({
        'role': 'model',
        'parts': [{'text': 'Understood. I will respond in $language.'}],
      });

      for (var msg in conversationHistory.take(5)) {
        contents.add({
          'role': msg.role == 'assistant' ? 'model' : 'user',
          'parts': [{'text': msg.text}],
        });
      }

      contents.add({
        'role': 'user',
        'parts': [{'text': newUserMessage}],
      });

      final Map<String, dynamic> requestBody = {
        'contents': contents,
        'generationConfig': {
          'temperature': 0.2,
          'maxOutputTokens': 1500,
        },
        'safetySettings': [
          {
            'category': 'HARM_CATEGORY_HARASSMENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_HATE_SPEECH',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
        ]
      };

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        } else {
          return "I'm sorry, I couldn't generate a response for that.";
        }
      } else {
        return 'API Error ${response.statusCode}: Could not get a response.';
      }
    } catch (e) {
      return 'Network Error: ${e.toString()}';
    }
  }
}
