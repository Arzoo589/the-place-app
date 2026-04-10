import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // The file you just generated!
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // This lets us check if we are on Web

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // The Web Security Fix: Only subscribe to topics on Mobile (Android/iOS)
  if (!kIsWeb) {
    await FirebaseMessaging.instance.subscribeToTopic('official_notices');
  } else {
    print("Skipping topic subscription: Not supported on Web.");
  }

  runApp(const ThePlaceApp());
}

class ThePlaceApp extends StatelessWidget {
  const ThePlaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'The Place',
      theme: AppTheme.lightTheme, // Using our Indigo theme
      home: const LoginScreen(), 
    );
  }
}