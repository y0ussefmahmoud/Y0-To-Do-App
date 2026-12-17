// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';
import '../services/speech_service.dart';
import '../services/notification_service.dart';

/// Provider exposing the singleton AIService instance.
final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

/// Provider exposing the SpeechService instance.
final speechServiceProvider = Provider<SpeechService>((ref) {
  return SpeechService();
});

/// Provider exposing the NotificationService instance wired with Riverpod Ref.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.setRef(ref);
  return service;
});

/// Immutable state snapshot of the voice recognition engine.
class VoiceState {
  /// Whether speech recognition is actively capturing audio.
  final bool isListening;
  
  /// Whether the speech recognizer has been successfully initialized.
  final bool isInitialized;
  
  /// Error message string if a failure occurred.
  final String? error;
  
  /// Most recently transcribed speech text.
  final String? lastRecognizedText;

  VoiceState({
    this.isListening = false,
    this.isInitialized = false,
    this.error,
    this.lastRecognizedText,
  });

  /// Creates a copy of VoiceState with optional updated fields.
  VoiceState copyWith({
    bool? isListening,
    bool? isInitialized,
    String? error,
    String? lastRecognizedText,
  }) {
    return VoiceState(
      isListening: isListening ?? this.isListening,
      isInitialized: isInitialized ?? this.isInitialized,
      error: error ?? this.error,
      lastRecognizedText: lastRecognizedText ?? this.lastRecognizedText,
    );
  }
}

/// StateNotifier orchestrating voice recognition and synthesis.
class VoiceNotifier extends StateNotifier<VoiceState> {
  final SpeechService _speechService;

  VoiceNotifier(this._speechService) : super(VoiceState());

  /// Initializes the underlying speech engine and requests microphone permissions.
  Future<void> initialize() async {
    final success = await _speechService.initialize();
    state = state.copyWith(
      isInitialized: success,
      error: success ? null : 'Failed to initialize voice service',
    );
  }

  /// Begins audio capture and passes transcribed speech text to [onResult].
  Future<void> startListening({
    required Function(String) onResult,
  }) async {
    if (!state.isInitialized) {
      await initialize();
    }

    if (!state.isInitialized) {
      return;
    }

    state = state.copyWith(isListening: true, error: null);

    await _speechService.startListening(
      onResult: (text) {
        state = state.copyWith(
          isListening: false,
          lastRecognizedText: text,
        );
        onResult(text);
      },
      onError: (error) {
        state = state.copyWith(
          isListening: false,
          error: error,
        );
      },
    );
  }

  /// Halts speech capture.
  Future<void> stopListening() async {
    await _speechService.stopListening();
    state = state.copyWith(isListening: false);
  }

  /// Reads [text] aloud using speech synthesis.
  Future<void> speak(String text) async {
    await _speechService.speak(text);
  }

  /// Parses voice command text into structured [VoiceCommand] action data.
  VoiceCommand processCommand(String text) {
    return _speechService.processVoiceCommand(text);
  }

  @override
  void dispose() {
    _speechService.dispose();
    super.dispose();
  }
}

/// Provider managing speech recognition and audio interaction state.
final voiceProvider = StateNotifierProvider<VoiceNotifier, VoiceState>((ref) {
  final speechService = ref.read(speechServiceProvider);
  return VoiceNotifier(speechService);
});

/// Immutable state containing AI-generated task suggestions.
class SmartSuggestionsState {
  /// Generated suggestions list.
  final List<String> suggestions;
  
  /// Loading state indicator.
  final bool isLoading;

  SmartSuggestionsState({
    this.suggestions = const [],
    this.isLoading = false,
  });

  /// Creates a copy of SmartSuggestionsState with optional updated fields.
  SmartSuggestionsState copyWith({
    List<String>? suggestions,
    bool? isLoading,
  }) {
    return SmartSuggestionsState(
      suggestions: suggestions ?? this.suggestions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// StateNotifier generating context-aware smart task suggestions.
class SmartSuggestionsNotifier extends StateNotifier<SmartSuggestionsState> {
  final AIService _aiService;
  Timer? _refreshTimer;
  List<String> _lastRecentTasks = [];

  SmartSuggestionsNotifier(this._aiService) : super(SmartSuggestionsState()) {
    _startRefreshTimer();
  }

  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      if (_lastRecentTasks.isNotEmpty) {
        loadSuggestions(_lastRecentTasks);
      }
    });
  }

  /// Generates contextual task suggestions from recent task titles.
  void loadSuggestions(List<String> recentTasks) {
    _lastRecentTasks = recentTasks;
    state = state.copyWith(isLoading: true);
    
    final suggestions = _aiService.getSmartSuggestions(recentTasks);
    
    state = state.copyWith(
      suggestions: suggestions,
      isLoading: false,
    );
  }

  /// Clears cache and re-evaluates suggestions.
  void refreshSuggestions() {
    _aiService.clearCache();
    if (_lastRecentTasks.isNotEmpty) {
      loadSuggestions(_lastRecentTasks);
    }
  }

  /// Analyzes task text to extract date, time, priority, and category.
  TaskAnalysis analyzeTask(String text) {
    return _aiService.analyzeTaskText(text);
  }

  /// Produces productivity insights and statistics from completed tasks.
  ProductivityAnalysis analyzeProductivity(List<Map<String, dynamic>> completedTasks) {
    return _aiService.analyzeProductivity(completedTasks);
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}

/// Provider exposing smart contextual suggestions state.
final smartSuggestionsProvider = StateNotifierProvider<SmartSuggestionsNotifier, SmartSuggestionsState>((ref) {
  final aiService = ref.read(aiServiceProvider);
  return SmartSuggestionsNotifier(aiService);
});

/// Family provider performing real-time NLP analysis on a provided task text string.
final taskAnalysisProvider = Provider.family<TaskAnalysis, String>((ref, taskText) {
  final aiService = ref.read(aiServiceProvider);
  return aiService.analyzeTaskText(taskText);
});
