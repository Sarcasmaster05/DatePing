import 'package:flutter/foundation.dart';

import '../core/database/product_dao.dart';
import '../core/constants/app_strings.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notify30d = true;
  bool _notify7d = true;
  bool _notify0d = true;
  String _theme = 'system';

  bool get notify30d => _notify30d;
  bool get notify7d => _notify7d;
  bool get notify0d => _notify0d;
  String get theme => _theme;

  Future<void> loadSettings() async {
    final settings = await ProductDao.instance.getAllSettings();
    _notify30d = settings[AppStrings.settingNotify30d] == 'true';
    _notify7d = settings[AppStrings.settingNotify7d] == 'true';
    _notify0d = settings[AppStrings.settingNotify0d] == 'true';
    _theme = settings[AppStrings.settingTheme] ?? 'system';
    notifyListeners();
  }

  Future<void> setNotify30d(bool value) async {
    _notify30d = value;
    await ProductDao.instance
        .saveSetting(AppStrings.settingNotify30d, value.toString());
    notifyListeners();
  }

  Future<void> setNotify7d(bool value) async {
    _notify7d = value;
    await ProductDao.instance
        .saveSetting(AppStrings.settingNotify7d, value.toString());
    notifyListeners();
  }

  Future<void> setNotify0d(bool value) async {
    _notify0d = value;
    await ProductDao.instance
        .saveSetting(AppStrings.settingNotify0d, value.toString());
    notifyListeners();
  }

  Future<void> setTheme(String value) async {
    _theme = value;
    await ProductDao.instance.saveSetting(AppStrings.settingTheme, value);
    notifyListeners();
  }
}
