import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = PreferencesService.instance;
    return AnimatedBuilder(
      animation: prefs,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(children: [
          const ListTile(title: Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold))),
          SwitchListTile(
            title: const Text('Dark theme'),
            subtitle: const Text('Use a dark interface'),
            value: prefs.darkMode,
            onChanged: prefs.setDarkMode,
          ),
          const Divider(),
          const ListTile(title: Text('File browsing', style: TextStyle(fontWeight: FontWeight.bold))),
          SwitchListTile(
            title: const Text('Show hidden files'),
            subtitle: const Text('Display names beginning with a dot'),
            value: prefs.showHidden,
            onChanged: prefs.setShowHidden,
          ),
          SwitchListTile(
            title: const Text('Folders first'),
            value: prefs.foldersFirst,
            onChanged: prefs.setFoldersFirst,
          ),
          SwitchListTile(
            title: const Text('Grid view'),
            subtitle: const Text('Use a three-column file grid'),
            value: prefs.gridView,
            onChanged: prefs.setGridView,
          ),
          const Divider(),
          const ListTile(title: Text('About', style: TextStyle(fontWeight: FontWeight.bold))),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('FileFlow'),
            subtitle: Text('Offline-first Android file manager • Initial release'),
          ),
        ]),
      ),
    );
  }
}
