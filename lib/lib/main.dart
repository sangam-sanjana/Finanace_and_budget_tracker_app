import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  bool isDarkTheme = prefs.getBool('isDarkTheme') ?? false; // Load theme preference
  runApp(MyApp(isLoggedIn: isLoggedIn, isDarkTheme: isDarkTheme));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final bool isDarkTheme; // Add theme preference
  const MyApp({super.key, required this.isLoggedIn, required this.isDarkTheme});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance & Budget Tracker',
      theme: ThemeData(
        primarySwatch: Colors.green,
        brightness: Brightness.light, // Light theme
        fontFamily: 'Poppins',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.green,
        brightness: Brightness.dark, // Dark theme
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[850],
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      themeMode: isDarkTheme ? ThemeMode.dark : ThemeMode.light, // Set theme mode
      home: SplashScreen(isLoggedIn: isLoggedIn),
      debugShowCheckedModeBanner: false,
    );
  }
}