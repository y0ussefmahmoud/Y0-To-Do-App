// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/app_settings.dart';
import '../providers/ai_provider.dart';
import '../utils/error_handler.dart';

/// Provider for the Hive box storing application settings.
final settingsBoxProvider = Provider<Box<AppSettings>>((ref) {
  throw UnimplementedError('settingsBoxProvider must be overridden in main.dart');
});

/// StateNotifier managing user settings state and persistence.
class SettingsNotifier extends StateNotifier<AppSettings> {
  final Box<AppSettings> _box;
  final Ref _ref;

  SettingsNotifier(this._box, this._ref) : super(_getInitialSettings(_box));

  static AppSettings _getInitialSettings(Box<AppSettings> box) {
    try {
      if (box.isNotEmpty) {
        final settings = box.getAt(0);
        if (settings != null) {
          return AppSettings.fromMap(settings.toMap());
        }
      }
    } catch (e) {
      ErrorHandler.logWarning('Error reading settings from box: $e. Using default settings.');
    }
    return const AppSettings();
  }

  /// Updates active theme appearance mode ('light', 'dark', or 'system').
  Future<void> updateThemeMode(String mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveSettings();
  }

  /// Updates active application language locale code ('ar' or 'en').
  Future<void> updateLanguage(String lang) async {
    state = state.copyWith(language: lang);
    await _saveSettings();
  }

  /// Toggles master notification reminders.
  Future<void> toggleNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveSettings();
  }

  /// Toggles sound effects.
  Future<void> toggleSound(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    await _saveSettings();
  }

  /// Updates text-to-speech reading speed.
  Future<void> updateSpeechRate(double rate) async {
    state = state.copyWith(speechRate: rate);
    await _saveSettings();
    
    try {
      final speechService = _ref.read(speechServiceProvider);
      await speechService.setSpeechRate(rate);
    } catch (e) {
      // SpeechService might be unavailable on some platforms
    }
  }

  /// Updates text-to-speech volume level.
  Future<void> updateSpeechVolume(double volume) async {
    state = state.copyWith(speechVolume: volume);
    await _saveSettings();
    
    try {
      final speechService = _ref.read(speechServiceProvider);
      await speechService.setVolume(volume);
    } catch (e) {
      // SpeechService might be unavailable on some platforms
    }
  }

  /// Updates text-to-speech pitch level.
  Future<void> updateSpeechPitch(double pitch) async {
    state = state.copyWith(speechPitch: pitch);
    await _saveSettings();
    
    try {
      final speechService = _ref.read(speechServiceProvider);
      await speechService.setPitch(pitch);
    } catch (e) {
      // SpeechService might be unavailable on some platforms
    }
  }

  /// Updates advance reminder offset in minutes.
  Future<void> updateNotificationMinutesBefore(int minutes) async {
    state = state.copyWith(notificationMinutesBefore: minutes);
    await _saveSettings();
  }

  /// Toggles exact due-time secondary notification.
  Future<void> toggleExactTimeNotifications(bool enabled) async {
    state = state.copyWith(exactTimeNotificationsEnabled: enabled);
    await _saveSettings();
  }

  /// Updates user greeting profile name.
  Future<void> updateUserName(String name) async {
    state = state.copyWith(userName: name);
    await _saveSettings();
  }

  /// Toggles biometric or passcode app lock.
  Future<void> toggleAppLock(bool enabled) async {
    state = state.copyWith(appLockEnabled: enabled);
    await _saveSettings();
  }

  /// Resets all application settings to default factory values.
  Future<void> resetToDefaults() async {
    state = const AppSettings();
    await _saveSettings();
    
    try {
      final speechService = _ref.read(speechServiceProvider);
      await speechService.setSpeechRate(state.speechRate);
      await speechService.setVolume(state.speechVolume);
      await speechService.setPitch(state.speechPitch);
    } catch (e) {
      // SpeechService might be unavailable
    }
  }

  Future<void> _saveSettings() async {
    try {
      if (_box.isEmpty) {
        await _box.add(state);
      } else {
        await _box.putAt(0, state);
      }
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'SettingsNotifier._saveSettings');
    }
  }
}

/// Provider exposing AppSettings state.
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return SettingsNotifier(box, ref);
});

/// Provider resolving the ThemeMode enum corresponding to the settings themeMode string.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider);
  switch (settings.themeMode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
});

/// Provider resolving Flutter Locale from settings language string.
final localeProvider = Provider<Locale>((ref) {
  final settings = ref.watch(settingsProvider);
  switch (settings.language) {
    case 'en':
      return const Locale('en');
    case 'ar':
    default:
      return const Locale('ar');
  }
});
