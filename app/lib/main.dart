import 'package:IRRemote/screens/connect_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final ThemeData customTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF000000),

    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF000000),
      primary: Color(0xFFA2D5C6), // Hauptfarbe / Button (A2D5C6)
      secondary: Color(0xFFCFFFE2), // Akzent / Helle Kreise (CFFFE2)
      onSurface: Color(0xFFFFFFFF), // Text auf Hintergrund (000000)
      onPrimary: Color(0xFF000000), // Text auf Primary
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: customTheme,
      home: ConnectScreen(),
    );
  }
}
