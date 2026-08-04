import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const FriendsBookApp());
}

class FriendsBookApp extends StatelessWidget {
  const FriendsBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Friends Book',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
