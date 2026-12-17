// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/ai_provider.dart';
import '../services/speech_service.dart';

/// Voice input microphone button widget.
/// 
/// Captures speech input, coordinates real-time listening state animations,
/// displays input modals, and routes recognized voice commands.
class VoiceInputButton extends ConsumerStatefulWidget {
  /// Invoked when plain transcribed text is returned.
  final Function(String)? onTextReceived;
  
  /// Invoked when a structured voice command is recognized.
  final Function(VoiceCommand)? onCommandReceived;
  
  /// Tooltip message.
  final String? tooltip;
  
  /// Whether to render in miniature compact dimensions.
  final bool isCompact;

  const VoiceInputButton({
    super.key,
    this.onTextReceived,
    this.onCommandReceived,
    this.tooltip,
    this.isCompact = false,
  });

  @override
  ConsumerState<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends ConsumerState<VoiceInputButton> {
  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceProvider);
    final voiceNotifier = ref.read(voiceProvider.notifier);

    return Semantics(
      label: 'Voice input, ${voiceState.isListening ? 'listening' : 'ready'}',
      button: true,
      child: GestureDetector(
        onTap: () => _handleVoiceInput(voiceNotifier),
        child: Container(
          width: widget.isCompact ? 40 : 56,
          height: widget.isCompact ? 40 : 56,
          decoration: BoxDecoration(
            color: voiceState.isListening 
                ? Colors.red.withValues(alpha: 0.9)
                : Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(widget.isCompact ? 20 : 28),
            boxShadow: [
              BoxShadow(
                color: (voiceState.isListening ? Colors.red : Theme.of(context).primaryColor)
                    .withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            voiceState.isListening ? Icons.mic : Icons.mic_none,
            color: Colors.white,
            size: widget.isCompact ? 20 : 24,
          ),
        ).animate(target: voiceState.isListening ? 1 : 0)
          .scale(duration: 200.ms)
          .then()
          .shimmer(
            duration: 1000.ms,
            color: Colors.white.withValues(alpha: 0.5),
          ),
      ),
    );
  }

  Future<void> _handleVoiceInput(VoiceNotifier voiceNotifier) async {
    final voiceState = ref.read(voiceProvider);
    
    if (voiceState.isListening) {
      await voiceNotifier.stopListening();
      return;
    }

    _showVoiceDialog();

    await voiceNotifier.startListening(
      onResult: (text) {
        Navigator.of(context).pop();
        _handleVoiceResult(text, voiceNotifier);
      },
    );
  }

  void _showVoiceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic, color: Colors.red),
            SizedBox(width: 8),
            Text('Listening...'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('Speak now...'),
            const SizedBox(height: 8),
            Text(
              'Examples:\n"Add task meeting tomorrow"\n"Search work tasks"',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(voiceProvider.notifier).stopListening();
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _handleVoiceResult(String text, VoiceNotifier voiceNotifier) {
    if (text.isEmpty) return;

    final command = voiceNotifier.processCommand(text);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Recognized: "$text"'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    if (widget.onCommandReceived != null) {
      widget.onCommandReceived!(command);
    } else if (widget.onTextReceived != null) {
      widget.onTextReceived!(text);
    }

    _speakConfirmation(command);
  }

  void _speakConfirmation(VoiceCommand command) {
    String confirmation = '';
    
    switch (command.type) {
      case VoiceCommandType.addTask:
        confirmation = 'Task added';
        break;
      case VoiceCommandType.search:
        confirmation = 'Searching';
        break;
      case VoiceCommandType.showTasks:
        confirmation = 'Showing tasks';
        break;
      case VoiceCommandType.completeTask:
        confirmation = 'Task marked complete';
        break;
      case VoiceCommandType.deleteTask:
        confirmation = 'Task deleted';
        break;
      default:
        confirmation = 'Command unrecognized';
    }

    ref.read(voiceProvider.notifier).speak(confirmation);
  }
}

/// Compact inline microphone button for text input fields.
class CompactVoiceButton extends ConsumerWidget {
  final Function(String) onTextReceived;
  final String? tooltip;

  const CompactVoiceButton({
    super.key,
    required this.onTextReceived,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: tooltip ?? 'Voice input',
      child: VoiceInputButton(
        isCompact: true,
        onTextReceived: onTextReceived,
      ),
    );
  }
}
