import 'package:flutter/material.dart';
import '../../model/settings/app_settings.dart';
import '../../data/repositories/settings/settings_repository.dart';

class AppSettingsState extends ChangeNotifier {
  final AppSettingsRepository _repository;
  AppSettings _settings;

  // Loading state
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // Error state
  String? _error;
  String? get error => _error;

  AppSettingsState({
    required AppSettingsRepository repository,
    AppSettings? initialSettings,
  }) : _repository = repository,
       _settings = initialSettings ?? AppSettings(themeColor: ThemeColor.blue) {
    // Load settings when state is created
    _loadSettings();
  }

  // Getters
  ThemeColor get theme => _settings.themeColor;
  Color get themeColor => _settings.themeColor.color;
  Color get backgroundColor => _settings.themeColor.backgroundColor;
  AppSettings get settings => _settings;

  // Load settings from repository
  Future<void> _loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _repository.load();
      _isLoading = false;
    } catch (e) {
      _error = 'Failed to load settings: $e';
      _isLoading = false;
    }

    notifyListeners();
  }

  // Update theme and persist
  Future<void> updateTheme(ThemeColor newTheme) async {
    // Don't update if same theme
    if (_settings.themeColor == newTheme) return;

    // Update locally
    _settings = _settings.copyWith(themeColor: newTheme);
    notifyListeners();

    // Persist to repository
    try {
      await _repository.save(_settings);
    } catch (e) {
      _error = 'Failed to save settings: $e';
      notifyListeners();
    }
  }

  // Reload settings from repository
  Future<void> reload() async {
    await _loadSettings();
  }
}
