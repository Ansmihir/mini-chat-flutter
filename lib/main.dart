import 'package:flutter/material.dart';

import 'screens/chat_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatefulWidget {
  const MiniChatApp({super.key});

  @override
  State<MiniChatApp> createState() => _MiniChatAppState();
}

class _MiniChatAppState extends State<MiniChatApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: ChatScreen(isDarkMode: _isDarkMode, onToggleTheme: _toggleTheme),
    );
  }
}
