import 'package:flutter/material.dart';
import '../../features/home/screens/home_screen.dart';

class AppRoutes {
  static const String login = '/';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => const HomeScreen(),
    );
  }
}
