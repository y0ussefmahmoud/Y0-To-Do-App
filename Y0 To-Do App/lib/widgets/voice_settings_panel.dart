// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import 'settings_section.dart';

/// Configuration panel widget for adjusting speech rate, pitch, volume, and audio feedback.
class VoiceSettingsPanel extends StatelessWidget {
  final AppSettings settings;
  final Function(double) onSpeechRateChanged;
  final Function(double) onSpeechVolumeChanged;
  final Function(double) onSpeechPitchChanged;
  final Function(bool) onSoundToggle;

  const VoiceSettingsPanel({
    super.key,
    required this.settings,
    required this.onSpeechRateChanged,
    required this.onSpeechVolumeChanged,
    required this.onSpeechPitchChanged,
    required this.onSoundToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Column(
        children: [
          const SettingsSection(
            title: 'Voice Settings',
            icon: Icons.record_voice_over,
          ),
          
          // Sound Toggle
          SwitchListTile(
            secondary: Icon(
              settings.soundEnabled 
                  ? Icons.volume_up 
                  : Icons.volume_off,
              color: theme.colorScheme.primary,
            ),
            title: const Text('Enable Sound'),
            subtitle: const Text('Play system sounds and text-to-speech'),
            value: settings.soundEnabled,
            onChanged: onSoundToggle,
          ),
          
          if (settings.soundEnabled) ...[
            // Speech Rate Slider
            ListTile(
              leading: Icon(
                Icons.speed,
                color: theme.colorScheme.primary,
              ),
              title: const Text('Reading Speed'),
              subtitle: Text('${(settings.speechRate * 100).toInt()}%'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _testSpeech(context, 'test rate'),
                    tooltip: 'Test',
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => onSpeechRateChanged(0.5),
                    tooltip: 'Reset',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Slider(
                value: settings.speechRate,
                min: 0.1,
                max: 1.0,
                divisions: 9,
                activeColor: theme.colorScheme.primary,
                onChanged: onSpeechRateChanged,
              ),
            ),
            
            // Speech Volume Slider
            ListTile(
              leading: Icon(
                _getVolumeIcon(settings.speechVolume),
                color: theme.colorScheme.primary,
              ),
              title: const Text('Volume'),
              subtitle: Text('${(settings.speechVolume * 100).toInt()}%'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _testSpeech(context, 'test volume'),
                    tooltip: 'Test',
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => onSpeechVolumeChanged(0.8),
                    tooltip: 'Reset',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Slider(
                value: settings.speechVolume,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                activeColor: theme.colorScheme.primary,
                onChanged: onSpeechVolumeChanged,
              ),
            ),
            
            // Speech Pitch Slider
            ListTile(
              leading: Icon(
                Icons.graphic_eq,
                color: theme.colorScheme.primary,
              ),
              title: const Text('Voice Pitch'),
              subtitle: Text(settings.speechPitch.toStringAsFixed(1)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _testSpeech(context, 'test pitch'),
                    tooltip: 'Test',
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => onSpeechPitchChanged(1.0),
                    tooltip: 'Reset',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Slider(
                value: settings.speechPitch,
                min: 0.5,
                max: 2.0,
                divisions: 15,
                activeColor: theme.colorScheme.primary,
                onChanged: onSpeechPitchChanged,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getVolumeIcon(double volume) {
    if (volume == 0.0) {
      return Icons.volume_off;
    } else if (volume < 0.5) {
      return Icons.volume_down;
    } else {
      return Icons.volume_up;
    }
  }

  void _testSpeech(BuildContext context, String testType) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Testing $testType'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error testing audio: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
