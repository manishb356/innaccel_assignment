import 'package:flutter/material.dart';

import 'ui/home_screen.dart';

void main() {
  runApp(const InnAccelApp());
}

class InnAccelApp extends StatelessWidget {
  const InnAccelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'innaccel_assignment', home: const HomeScreen());
  }
}
