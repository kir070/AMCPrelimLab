import 'package:AI_Persona/firebase_options.dart';
import 'package:AI_Persona/services/auth_wrapper.dart';
import 'package:AI_Persona/services/theme_provider.dart';
import 'package:AI_Persona/services/language_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeNotifier(darkTheme)),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, ThemeNotifier themeNotifier, child) {
          return MaterialApp(
            title: 'ai.persona',
            theme: themeNotifier.getTheme(),
            debugShowCheckedModeBanner: false,
            home: AuthWrapper(), 
          );
        },
      ),
    );
  }
}
