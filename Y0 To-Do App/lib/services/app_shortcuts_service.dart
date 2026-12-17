// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

/// App Launcher Quick Actions service.
///
/// Enables long-press app icon shortcuts on mobile home screens:
/// 1. Add Task (action_add_task)
/// 2. Voice Input (action_voice)
/// 3. Today's Statistics (action_stats)
class AppShortcutsService {
  static final AppShortcutsService _instance = AppShortcutsService._internal();
  factory AppShortcutsService() => _instance;
  AppShortcutsService._internal();

  final QuickActions _quickActions = const QuickActions();
  void Function(String shortcutType)? onShortcutReceived;

  /// Pending voice-input request triggered by the `action_voice` quick action.
  ///
  /// Consumed exactly once by the home screen on its next build so the
  /// shortcut can open the voice input sheet even on cold start.
  bool _voiceInputRequested = false;

  /// Marks that the voice input sheet should open on the next home build.
  void requestVoiceInput() => _voiceInputRequested = true;

  /// Returns and clears the pending voice input request flag.
  bool consumeVoiceInputRequest() {
    final requested = _voiceInputRequested;
    _voiceInputRequested = false;
    return requested;
  }

  /// Initializes quick action handlers and registers platform shortcuts.
  void initialize({void Function(String shortcutType)? handler}) {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    if (handler != null) {
      onShortcutReceived = handler;
    }

    try {
      _quickActions.initialize((shortcutType) {
        if (onShortcutReceived != null) {
          onShortcutReceived!(shortcutType);
        }
      });

      _quickActions.setShortcutItems(const <ShortcutItem>[
        ShortcutItem(
          type: 'action_add_task',
          localizedTitle: 'إضافة مهمة جديدة',
          icon: 'ic_launcher',
        ),
        ShortcutItem(
          type: 'action_voice',
          localizedTitle: 'إدخال صوتي',
          icon: 'ic_launcher',
        ),
        ShortcutItem(
          type: 'action_stats',
          localizedTitle: 'إحصائيات اليوم',
          icon: 'ic_launcher',
        ),
      ]);
    } catch (e) {
      debugPrint('AppShortcutsService error: $e');
    }
  }
}
