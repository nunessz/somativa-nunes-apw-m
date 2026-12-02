import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'tema.dart';

void main() => runApp(MangeFlixApp(api: ApiService()));

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key, required this.api});

  final ApiService api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MangeFlix',
      debugShowCheckedModeBanner: false,
      theme: tema,
      home: LoginScreen(api: api),
    );
  }
}
