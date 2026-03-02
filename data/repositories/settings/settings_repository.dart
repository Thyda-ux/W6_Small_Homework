import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../../model/settings/app_settings.dart';

/// Abstract repository for app settings
abstract class AppSettingsRepository {
  /// Load settings from persistent storage
  Future<AppSettings> load();
  
  /// Save settings to persistent storage
  Future<void> save(AppSettings settings);
}

/// Mock implementation for development/testing
class AppSettingsRepositoryMock implements AppSettingsRepository {
  // Simulate storage delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<AppSettings> load() async {
    await _simulateDelay();
    // Return default settings (blue theme)
    return AppSettings(themeColor: ThemeColor.blue);
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _simulateDelay();
    print('Settings saved: ${settings.themeColor}');
    // In a real implementation, this would write to file
    return;
  }
}

/// File-based implementation for production
class AppSettingsRepositoryFile implements AppSettingsRepository {
  static const String _fileName = 'app_settings.json';
  
  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  @override
  Future<AppSettings> load() async {
    try {
      final file = await _getFile();
      
      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents);
        
        // Parse theme color from string
        final themeColorString = json['themeColor'] as String;
        final themeColor = ThemeColor.values.firstWhere(
          (e) => e.toString() == themeColorString,
          orElse: () => ThemeColor.blue,
        );
        
        return AppSettings(themeColor: themeColor);
      }
    } catch (e) {
      print('Error loading settings: $e');
    }
    
    // Return default if file doesn't exist or error occurs
    return AppSettings(themeColor: ThemeColor.blue);
  }

  @override
  Future<void> save(AppSettings settings) async {
    try {
      final file = await _getFile();
      
      final json = {
        'themeColor': settings.themeColor.toString(),
      };
      
      await file.writeAsString(jsonEncode(json));
    } catch (e) {
      print('Error saving settings: $e');
    }
  }
}