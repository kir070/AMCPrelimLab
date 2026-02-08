import 'package:flutter/material.dart';

class ThemeNotifier with ChangeNotifier {
  ThemeData _themeData;

  ThemeNotifier(this._themeData);

  getTheme() => _themeData;

  setTheme(ThemeData themeData) async {
    _themeData = themeData;
    notifyListeners();
  }
}

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Color(0xFF4CA1AF),
  colorScheme: ColorScheme.dark(
    primary: Color(0xFF4CA1AF),
    secondary: Colors.cyanAccent,
    background: Color(0xFF2C3E50),
    surface: Colors.white.withOpacity(0.1),
    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onBackground: Colors.white,
    onSurface: Colors.white70,
  ),
  scaffoldBackgroundColor: Color(0xFF2C3E50),
  textTheme: TextTheme(
    displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
    bodyLarge: TextStyle(fontSize: 16, color: Colors.white),
  ),
  inputDecorationTheme: InputDecorationTheme(
    labelStyle: TextStyle(color: Colors.white70),
    prefixIconColor: Colors.white70,
    filled: true,
    fillColor: Colors.white.withOpacity(0.1),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: Colors.white70, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: Colors.cyanAccent, width: 2),
    ),
  ),
);

final lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Color(0xFF007A7C),
  colorScheme: ColorScheme.light(
    primary: Color(0xFF007A7C),
    secondary: Color(0xFF0056b3),
    background: Color(0xFFF0F2F5),
    surface: Colors.white,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: Colors.black87,
    onSurface: Colors.black87,
  ),
  scaffoldBackgroundColor: Color(0xFFF0F2F5),
  textTheme: TextTheme(
     displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.black87),
     bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
  ),
  inputDecorationTheme: InputDecorationTheme(
    labelStyle: TextStyle(color: Colors.grey[600]),
    prefixIconColor: Colors.grey[600],
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: Color(0xFF007A7C), width: 2),
    ),
  ),
);
