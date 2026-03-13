import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/fishing_screen.dart';
import 'screens/dex_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(LetsGoFishing());
}

class LetsGoFishing extends StatefulWidget {
  @override
  State<LetsGoFishing> createState() => _LetsGoFishingState();
}

class _LetsGoFishingState extends State<LetsGoFishing> {
  int _currentIndex = 0;
  bool isDarkMode = false;

  List<String> recentCatches = [];
  Set<String> caughtFish = {};

  void resetData() {
    setState(() {
      recentCatches.clear();
      caughtFish.clear();
    });
  }

  void addCaughtFish(String fishName) {
    setState(() {
      caughtFish.add(fishName);
      recentCatches.insert(0, fishName);
      if (recentCatches.length > 5) {
        recentCatches.removeLast();
      }
    });
  }

  void toggleDarkMode(bool value) {
    setState(() {
      isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(recentCatches: recentCatches),
      FishingScreen(onFishCaught: addCaughtFish),
      DexScreen(caughtFish: caughtFish),
      SettingsScreen(
        isDarkMode: isDarkMode,
        onDarkModeChanged: toggleDarkMode,
        onResetData: resetData,
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lets Go Fishing',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      
      home: Scaffold(
        body: screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.anchor), label: "Fishing"),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: "Fish-Dex"),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
          ],
        ),
      ),
    );
  }
}





