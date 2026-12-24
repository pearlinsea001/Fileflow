import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService extends ChangeNotifier {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  bool darkMode = false;
  bool showHidden = false;
  bool foldersFirst = true;
  bool gridView = false;
  int accentColor = 0xFF536DFE;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    darkMode = prefs.getBool('darkMode') ?? false;
    showHidden = prefs.getBool('showHidden') ?? false;
    foldersFirst = prefs.getBool('foldersFirst') ?? true;
    gridView = prefs.getBool('gridView') ?? false;
    accentColor = prefs.getInt('accentColor') ?? 0xFF536DFE;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setShowHidden(bool value) async {
    showHidden = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showHidden', value);
    notifyListeners();
  }

  Future<void> setFoldersFirst(bool value) async {
    foldersFirst = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('foldersFirst', value);
    notifyListeners();
  }

  Future<void> setGridView(bool value) async {
    gridView = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('gridView', value);
    notifyListeners();
  }
}
