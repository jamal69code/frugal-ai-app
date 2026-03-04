import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Needed for Web check

// Ensure these match your actual folder structure
import 'services/auth_page.dart';
import 'screen/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // Corrected with your provided Firebase configuration
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBYJLIvR3vuJrAmGgdYrINzibnI3kR6Afk",
        authDomain: "frugal-ai-295b9.firebaseapp.com",
        databaseURL: "https://frugal-ai-295b9-default-rtdb.firebaseio.com",
        projectId: "frugal-ai-295b9",
        storageBucket: "frugal-ai-295b9.firebasestorage.app",
        messagingSenderId: "249527223824",
        appId: "1:249527223824:web:ea105579952463f3182c95",
        measurementId: "G-WXW9Y3Y7SR",
      ),
    );
  } else {
    // Android/iOS automatically use local config files
    await Firebase.initializeApp();
  }

  // Load user session state
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;

  runApp(FrugalAIApp(isLoggedIn: isLoggedIn));
}

class FrugalAIApp extends StatelessWidget {
  final bool isLoggedIn;
  FrugalAIApp({required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frugal AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true, // For modern "Round Icon" style
      ),
      initialRoute: isLoggedIn ? '/home' : '/auth',
      routes: {
        '/auth': (context) => AuthPage(),
        '/home': (context) => HomePage(),
      },
    );
  }
}
