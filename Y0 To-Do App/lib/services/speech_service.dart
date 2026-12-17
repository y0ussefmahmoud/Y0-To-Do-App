// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

/// Speech recognition and text-to-speech service.
/// 
/// Key capabilities:
/// - Speech-to-text audio capture and transcription
/// - Text-to-speech audio rendering
/// - Voice command pattern recognition
/// - Automatic idle resource reclamation (5-minute inactivity timeout)
class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  
  factory SpeechService() => _instance;
  
  SpeechService._internal();

  SpeechToText? _speechToText;
  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isListening = false;
  Timer? _idleTimer;
  static const _idleTimeout = Duration(minutes: 5);

  /// Initializes speech recognition and TTS engines with microphone permissions.
  /// 
  /// Returns `true` if initialization succeeded, otherwise `false`.
  Future<bool> initialize() async {
    if (_isInitialized) {
      _resetIdleTimer();
      return true;
    }

    try {
      final micPermission = await Permission.microphone.request();
      if (!micPermission.isGranted) {
        debugPrint('Microphone permission denied - speech services disabled');
        return false;
      }
      debugPrint('Microphone permission granted');

      _speechToText = SpeechToText();
      _flutterTts = FlutterTts();

      debugPrint('Initializing Speech to Text...');
      final sttAvailable = await _speechToText!.initialize(
        onError: (error) => debugPrint('STT Error: $error'),
        onStatus: (status) => debugPrint('STT Status: $status'),
      );

      if (!sttAvailable) {
        debugPrint('Failed to initialize Speech to Text engine');
        return false;
      }
      debugPrint('Speech to Text engine initialized successfully');

      await _initializeTTS();

      _isInitialized = true;
      _resetIdleTimer();

      debugPrint('SpeechService fully initialized');
      return true;
    } catch (e) {
      debugPrint('Error initializing SpeechService: $e');
      return false;
    }
  }

  /// Resets the idle timeout timer.
  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(_idleTimeout, _releaseResources);
  }

  /// Configures Text-to-Speech settings and preferred language.
  Future<void> _initializeTTS() async {
    if (_flutterTts == null) return;

    try {
      final arabicLanguages = ['ar-SA', 'ar', 'ar-SA-u-nu-latn', 'ar-SA-u-nu-arab'];
      String? selectedLanguage;

      for (final lang in arabicLanguages) {
        final available = await _flutterTts!.isLanguageAvailable(lang);
        if (available) {
          selectedLanguage = lang;
          break;
        }
      }

      if (selectedLanguage == null) {
        final englishAvailable = await _flutterTts!.isLanguageAvailable('en-US');
        selectedLanguage = englishAvailable ? 'en-US' : null;
      }

      if (selectedLanguage != null) {
        await _flutterTts!.setLanguage(selectedLanguage);
        debugPrint('TTS Language set to: $selectedLanguage');
      }

      await _flutterTts!.setSpeechRate(0.5);
      await _flutterTts!.setVolume(1.0);
      await _flutterTts!.setPitch(1.0);

    } catch (e) {
      debugPrint('Error initializing TTS: $e');
    }
  }

  /// Releases speech recognition and TTS engine resources on idle timeout.
  void _releaseResources() {
    _speechToText?.cancel();
    _flutterTts = null;
    _isInitialized = false;
    _isListening = false;
    debugPrint('Speech resources released due to inactivity');
  }

  /// Begins listening for voice input.
  Future<void> startListening({
    required Function(String) onResult,
    required Function(String) onError,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        onError('Failed to initialize speech recognition service');
        return;
      }
    }

    if (_isListening || _speechToText == null) return;

    try {
      await _speechToText!.listen(
        onResult: (result) {
          if (result.finalResult) {
            _resetIdleTimer();
            onResult(result.recognizedWords);
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'ar-SA',
      );
      _isListening = true;
    } catch (e) {
      onError('Error starting speech listening: $e');
    }
  }

  /// Stops the speech recognition listener.
  Future<void> stopListening() async {
    if (!_isListening || _speechToText == null) return;
    
    try {
      await _speechToText!.stop();
      _isListening = false;
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error stopping listening: $e');
    }
  }

  /// Converts input [text] to audio playback.
  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    if (_flutterTts == null) return;
    
    try {
      await _flutterTts!.speak(text);
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error speaking: $e');
    }
  }

  /// Immediately halts speech audio playback.
  Future<void> stopSpeaking() async {
    if (_flutterTts == null) return;
    
    try {
      await _flutterTts!.stop();
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error stopping speech: $e');
    }
  }

  /// Parses voice input text into recognized actions and parameters.
  VoiceCommand processVoiceCommand(String text) {
    final lowerText = text.toLowerCase();
    
    // Add task commands
    if (_containsAny(lowerText, ['أضف', 'اضف', 'add', 'create', 'new'])) {
      final taskText = _extractTaskFromCommand(text);
      return VoiceCommand(
        type: VoiceCommandType.addTask,
        data: {'taskText': taskText},
      );
    }
    
    // Search commands
    if (_containsAny(lowerText, ['ابحث', 'بحث', 'search', 'find'])) {
      final searchQuery = _extractSearchQuery(text);
      return VoiceCommand(
        type: VoiceCommandType.search,
        data: {'query': searchQuery},
      );
    }
    
    // View tasks commands
    if (_containsAny(lowerText, ['اعرض', 'عرض', 'show', 'display'])) {
      return VoiceCommand(
        type: VoiceCommandType.showTasks,
        data: {},
      );
    }
    
    // Complete task commands
    if (_containsAny(lowerText, ['اكمل', 'انهي', 'complete', 'finish', 'done'])) {
      return VoiceCommand(
        type: VoiceCommandType.completeTask,
        data: {'taskText': text},
      );
    }
    
    // Delete task commands
    if (_containsAny(lowerText, ['احذف', 'امسح', 'delete', 'remove'])) {
      return VoiceCommand(
        type: VoiceCommandType.deleteTask,
        data: {'taskText': text},
      );
    }
    
    // Fallback unknown command
    return VoiceCommand(
      type: VoiceCommandType.unknown,
      data: {'text': text},
    );
  }

  /// Checks if [text] contains any keyword from [words].
  bool _containsAny(String text, List<String> words) {
    return words.any((word) => text.contains(word));
  }

  /// Extracts task content from raw spoken add-command.
  String _extractTaskFromCommand(String command) {
    final commandWords = ['أضف', 'اضف', 'add', 'create', 'new', 'مهمة', 'task'];
    String result = command;
    
    for (String word in commandWords) {
      result = result.replaceAll(RegExp(word, caseSensitive: false), '').trim();
    }
    
    return result.isNotEmpty ? result : command;
  }

  /// Extracts query terms from raw spoken search-command.
  String _extractSearchQuery(String command) {
    final searchWords = ['ابحث', 'بحث', 'search', 'find', 'عن', 'about'];
    String result = command;
    
    for (String word in searchWords) {
      result = result.replaceAll(RegExp(word, caseSensitive: false), '').trim();
    }
    
    return result.isNotEmpty ? result : command;
  }

  /// Indicates if audio listener is actively recording.
  bool get isListening => _isListening;
  
  /// Indicates if service has finished initialization.
  bool get isInitialized => _isInitialized;
  
  /// Indicates if device speech recognition is available.
  bool get isAvailable => _speechToText?.isAvailable ?? false;

  /// Sets text-to-speech reading speed (0.0 to 1.0).
  Future<void> setSpeechRate(double rate) async {
    if (_flutterTts == null) return;
    
    try {
      await _flutterTts!.setSpeechRate(rate);
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error setting speech rate: $e');
    }
  }

  /// Sets text-to-speech volume level (0.0 to 1.0).
  Future<void> setVolume(double volume) async {
    if (_flutterTts == null) return;
    
    try {
      await _flutterTts!.setVolume(volume);
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error setting volume: $e');
    }
  }

  /// Sets text-to-speech voice pitch (0.5 to 2.0).
  Future<void> setPitch(double pitch) async {
    if (_flutterTts == null) return;
    
    try {
      await _flutterTts!.setPitch(pitch);
      _resetIdleTimer();
    } catch (e) {
      debugPrint('Error setting pitch: $e');
    }
  }

  /// Cancels timers and frees native audio resources.
  void dispose() {
    _idleTimer?.cancel();
    _releaseResources();
  }
}

/// Supported voice command action classifications.
enum VoiceCommandType {
  /// Add a new task
  addTask,
  
  /// Search existing tasks
  search,
  
  /// Navigate to tasks view
  showTasks,
  
  /// Mark a task completed
  completeTask,
  
  /// Remove a task
  deleteTask,
  
  /// Unrecognized command
  unknown,
}

/// Structured voice command parsing result.
class VoiceCommand {
  /// Command type identifier.
  final VoiceCommandType type;
  
  /// Associated payload arguments (e.g. taskText, query).
  final Map<String, dynamic> data;

  VoiceCommand({
    required this.type,
    required this.data,
  });
}
