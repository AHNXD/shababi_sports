import 'package:flutter/material.dart';
import 'package:shababi_admin/features/basketball/presentation/views/basketball_screen.dart';
import 'package:shababi_admin/features/home/presentation/views/home_screen.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/start_match_screen.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/volleyball_screen.dart';

class Routes {
  static Map<String, Widget Function(BuildContext)> routes = {
    HomeScreen.routeName: (context) => HomeScreen(),
    VolleyBallScreen.routeName: (context) => VolleyBallScreen(),
    StartMatchScreen.routeName: (_) => const StartMatchScreen(),
    BasketballScreen.routeName: (context) => BasketballScreen(),
  };
}
