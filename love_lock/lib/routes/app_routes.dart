import 'package:flutter/material.dart';
import '../presentation/love_message_screen/love_message_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/password_entry_screen/password_entry_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String loveMessage = '/love-message-screen';
  static const String splash = '/splash-screen';
  static const String passwordEntry = '/password-entry-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    loveMessage: (context) => const LoveMessageScreen(),
    splash: (context) => const SplashScreen(),
    passwordEntry: (context) => const PasswordEntryScreen(),
    // TODO: Add your other routes here
  };
}
