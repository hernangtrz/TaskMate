import 'package:flutter/material.dart';

class ThemeChanger with ChangeNotifier {
  ThemeData _themeData;

  ThemeChanger(this._themeData);

  get theme => _themeData;

  setTheme(ThemeData theme) {
    _themeData = theme;
    notifyListeners(); // Notifica a los listeners para reconstruir los widgets dependientes del tema
  }
}
