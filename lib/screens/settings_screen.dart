import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Function(bool) onDarkModeChanged;
  final VoidCallback onResetData;

  const SettingsScreen({
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onResetData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Settings", style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 20),

            SwitchListTile(
              title: Text("Night Mode"),
              value: isDarkMode,
              onChanged: onDarkModeChanged,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                _confirmReset(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text("Reset Data", 
                style: TextStyle(
                color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Reset All Data"),
        content: Text("This erases all caught and recently caught fish."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel."),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              onResetData();
              Navigator.pop(context);
            },
            child: Text(
              "Reset.", style: TextStyle(
              color: Colors.white
              ),
            ),
          ),
        ],
      )
    );
  }
}
