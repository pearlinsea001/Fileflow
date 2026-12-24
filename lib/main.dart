import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferencesService.instance.load();
  runApp(const FileFlowApp());
}

class FileFlowApp extends StatefulWidget {
  const FileFlowApp({super.key});

  @override
  State<FileFlowApp> createState() => _FileFlowAppState();
}

class _FileFlowAppState extends State<FileFlowApp> {
  @override
  Widget build(BuildContext context) {
    final prefs = PreferencesService.instance;
    return AnimatedBuilder(
      animation: prefs,
      builder: (context, _) {
        return MaterialApp(
          title: 'FileFlow',
          debugShowCheckedModeBanner: false,
          themeMode: prefs.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Color(prefs.accentColor),
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Color(prefs.accentColor),
            brightness: Brightness.dark,
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
