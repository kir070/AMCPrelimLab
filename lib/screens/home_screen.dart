import 'package:flutter/material.dart';
import '../widgets/expertise_card.dart';
import './chat_screen.dart';
import '../models/expertise.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../services/language_provider.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDarkMode = themeNotifier.getTheme() == darkTheme;

    Future<void> _confirmLogout() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Confirm Logout'),
          content: Text('Are you sure you want to log out?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancel')),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await FirebaseAuth.instance.signOut();
      }
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode ? LinearGradient(
            colors: [Color(0xFF2C3E50), Color(0xFF4CA1AF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          color: isDarkMode ? null : Color(0xFFF0F2F5),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'ai',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300, color: isDarkMode ? Colors.white70 : Colors.grey[600]),
                        children: <TextSpan>[
                          TextSpan(text: '.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.cyanAccent : Theme.of(context).primaryColor)),
                          TextSpan(text: 'persona', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black87)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        DropdownButton<String>(
                          value: languageProvider.selectedLanguage,
                          dropdownColor: isDarkMode ? Color(0xFF2C3E50) : Colors.white,
                          style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
                          underline: Container(),
                          icon: Icon(Icons.language, color: isDarkMode ? Colors.white : Colors.black87),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              languageProvider.setLanguage(newValue);
                            }
                          },
                          items: <String>['English', 'Spanish', 'French', 'German', 'Filipino', 'Japanese', 'Korean']
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                        Switch(value: isDarkMode, onChanged: (value) {
                          themeNotifier.setTheme(value ? darkTheme : lightTheme);
                        }),
                        IconButton(
                          icon: Icon(Icons.logout, color: isDarkMode ? Colors.white : Colors.black87),
                          onPressed: _confirmLogout,
                        ),
                      ],
                    )
                  ],
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Choose Your Expert',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Select a specialist to begin your conversation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              SizedBox(height: 30),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: [
                      _buildExpertiseCard(context, Expertise.chef, Icons.restaurant_menu, 'Chef'),
                      _buildExpertiseCard(context, Expertise.veterinarian, Icons.pets, 'Veterinarian'),
                      _buildExpertiseCard(context, Expertise.mathEducator, Icons.calculate, 'Math Educator'),
                      _buildExpertiseCard(context, Expertise.psychology, Icons.psychology, 'Psychology'),
                      _buildExpertiseCard(context, Expertise.librarian, Icons.local_library, 'Librarian'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpertiseCard(BuildContext context, Expertise expertise, IconData icon, String label) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen.newSession(initialExpertise: expertise)),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isDarkMode ? Border.all(color: Colors.white.withOpacity(0.2)) : null,
          boxShadow: isDarkMode ? [] : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            )
          ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: isDarkMode ? Colors.cyanAccent : theme.primaryColor),
            SizedBox(height: 15),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
