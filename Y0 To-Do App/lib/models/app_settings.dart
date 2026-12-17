// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:hive/hive.dart';

part 'app_settings.g.dart';

/// User preferences and application configuration settings entity.
///
/// Manages theme mode, localization, speech synthesizer parameters,
/// notification offsets, user profile name, and biometric app lock.
@HiveType(typeId: 4)
class AppSettings {
  /// Theme appearance mode: 'light', 'dark', or 'system'.
  @HiveField(0)
  final String themeMode;
  
  /// Application language locale code: 'ar' or 'en'.
  @HiveField(1)
  final String language;
  
  /// Master toggle for task reminders and notifications.
  @HiveField(2)
  final bool notificationsEnabled;
  
  /// Master toggle for speech and UI sounds.
  @HiveField(3)
  final bool soundEnabled;
  
  /// Text-to-speech reading speed rate (0.1 - 1.0).
  @HiveField(4)
  final double speechRate;
  
  /// Text-to-speech audio volume level (0.0 - 1.0).
  @HiveField(5)
  final double speechVolume;
  
  /// Text-to-speech audio pitch level (0.5 - 2.0).
  @HiveField(6)
  final double speechPitch;
  
  /// Offset in minutes to trigger reminder prior to task due date.
  @HiveField(7)
  final int notificationMinutesBefore;
  
  /// Flag enabling secondary notification exactly at task scheduled time.
  @HiveField(8)
  final bool exactTimeNotificationsEnabled;
  
  /// User greeting display name.
  @HiveField(9)
  final String userName;

  /// Biometric or PIN passcode application lock toggle.
  @HiveField(10)
  final bool appLockEnabled;

  const AppSettings({
    this.themeMode = 'system',
    this.language = 'ar',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.speechRate = 0.5,
    this.speechVolume = 0.8,
    this.speechPitch = 1.0,
    this.notificationMinutesBefore = 60,
    this.exactTimeNotificationsEnabled = false,
    this.userName = 'User',
    this.appLockEnabled = false,
  });

  /// Creates a copy of this AppSettings with optional updated fields.
  AppSettings copyWith({
    String? themeMode,
    String? language,
    bool? notificationsEnabled,
    bool? soundEnabled,
    double? speechRate,
    double? speechVolume,
    double? speechPitch,
    int? notificationMinutesBefore,
    bool? exactTimeNotificationsEnabled,
    String? userName,
    bool? appLockEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      speechRate: speechRate ?? this.speechRate,
      speechVolume: speechVolume ?? this.speechVolume,
      speechPitch: speechPitch ?? this.speechPitch,
      notificationMinutesBefore: notificationMinutesBefore ?? this.notificationMinutesBefore,
      exactTimeNotificationsEnabled: exactTimeNotificationsEnabled ?? this.exactTimeNotificationsEnabled,
      userName: userName ?? this.userName,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    );
  }

  /// Serializes AppSettings to a map for disk persistence or export.
  Map<String, dynamic> toMap() {
    return {
      'themeMode': themeMode,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'soundEnabled': soundEnabled,
      'speechRate': speechRate,
      'speechVolume': speechVolume,
      'speechPitch': speechPitch,
      'notificationMinutesBefore': notificationMinutesBefore,
      'exactTimeNotificationsEnabled': exactTimeNotificationsEnabled,
      'userName': userName,
      'appLockEnabled': appLockEnabled,
    };
  }

  /// Deserializes AppSettings from a map with backward-compatible defaults.
  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      themeMode: map['themeMode'] as String? ?? 'system',
      language: map['language'] as String? ?? 'ar',
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      speechRate: (map['speechRate'] as num?)?.toDouble() ?? 0.5,
      speechVolume: (map['speechVolume'] as num?)?.toDouble() ?? 0.8,
      speechPitch: (map['speechPitch'] as num?)?.toDouble() ?? 1.0,
      notificationMinutesBefore: map['notificationMinutesBefore'] as int? ?? 60,
      exactTimeNotificationsEnabled: map['exactTimeNotificationsEnabled'] as bool? ?? false,
      userName: map['userName'] as String? ?? 'User',
      appLockEnabled: map['appLockEnabled'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.language == language &&
        other.notificationsEnabled == notificationsEnabled &&
        other.soundEnabled == soundEnabled &&
        other.speechRate == speechRate &&
        other.speechVolume == speechVolume &&
        other.speechPitch == speechPitch &&
        other.notificationMinutesBefore == notificationMinutesBefore &&
        other.exactTimeNotificationsEnabled == exactTimeNotificationsEnabled &&
        other.userName == userName &&
        other.appLockEnabled == appLockEnabled;
  }

  @override
  int get hashCode {
    return themeMode.hashCode ^
        language.hashCode ^
        notificationsEnabled.hashCode ^
        soundEnabled.hashCode ^
        speechRate.hashCode ^
        speechVolume.hashCode ^
        speechPitch.hashCode ^
        notificationMinutesBefore.hashCode ^
        exactTimeNotificationsEnabled.hashCode ^
        userName.hashCode ^
        appLockEnabled.hashCode;
  }
}
