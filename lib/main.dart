import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_config.dart';
import 'firebase_options.dart';
import 'services/deep_link_service.dart';
import 'screens/home_screen.dart';
import 'screens/setup_required_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  if (isFirebaseConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Anonim giriş — Firestore güvenlik kuralları giriş şartı arar.
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  if (firebaseReady) {
    await DeepLinkService.init();
  }

  runApp(HayvanBitkiSehirApp(firebaseReady: firebaseReady));
}

class HayvanBitkiSehirApp extends StatelessWidget {
  final bool firebaseReady;
  const HayvanBitkiSehirApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hayvan Bitki Şehir',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: firebaseReady ? const HomeScreen() : const SetupRequiredScreen(),
    );
  }
}
