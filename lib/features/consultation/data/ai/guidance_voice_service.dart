import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum VoicePlaybackState {
  stopped,
  playing,
  paused,
}

/// Service that provides clear, non-intrusive Text-to-Speech (TTS) reading
/// of medical orientation steps and indications for first-aid emergency care.
class GuidanceVoiceService extends ChangeNotifier {
  GuidanceVoiceService({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _initTts();
  }

  final FlutterTts _tts;
  VoicePlaybackState _state = VoicePlaybackState.stopped;
  int _currentStepIndex = 0;
  List<String> _steps = const [];
  bool _disposed = false;
  int _speechSessionId = 0;
  Timer? _delayTimer;

  VoicePlaybackState get state => _state;
  bool get isPlaying => _state == VoicePlaybackState.playing;
  bool get isPaused => _state == VoicePlaybackState.paused;
  bool get isStopped => _state == VoicePlaybackState.stopped;
  int get currentStepIndex => _currentStepIndex;
  int get totalSteps => _steps.length;
  List<String> get steps => _steps;

  String? get currentStepText {
    if (_steps.isEmpty ||
        _currentStepIndex < 0 ||
        _currentStepIndex >= _steps.length) {
      return null;
    }
    return _steps[_currentStepIndex];
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('es');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (e) {
      debugPrint('GuidanceVoiceService initialization notice: $e');
    }
  }

  /// Formats step text into a natural, clear sentence for voice guidance.
  /// Example: "Paso 1. Lavar la herida. Usa agua limpia para desinfectar."
  static String formatStepForSpeech(int index, String rawStep) {
    final value = rawStep.trim();
    if (value.isEmpty) return '';

    // Match leading step numbering if present (e.g., "1. ")
    final withoutLeadingNum = value.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '');

    final separator = RegExp(r'[:,.]').firstMatch(withoutLeadingNum);
    if (separator == null ||
        separator.start == 0 ||
        separator.end == withoutLeadingNum.length) {
      final text = withoutLeadingNum.endsWith('.')
          ? withoutLeadingNum
          : '$withoutLeadingNum.';
      return 'Paso ${index + 1}. $text';
    }

    final title = withoutLeadingNum.substring(0, separator.start).trim();
    final desc = withoutLeadingNum.substring(separator.end).trim();
    if (desc.isEmpty) {
      final cleanTitle = title.endsWith('.') ? title : '$title.';
      return 'Paso ${index + 1}. $cleanTitle';
    }

    final cleanTitle = title.endsWith('.') ? title : '$title.';
    final cleanDesc = desc.endsWith('.') ? desc : '$desc.';
    return 'Paso ${index + 1}. $cleanTitle $cleanDesc';
  }

  /// Starts or restarts voice reading of the provided orientation steps.
  /// If [rawSteps] is empty, [fallbackMessage] will be read.
  Future<void> start(List<String> rawSteps, {String? fallbackMessage}) async {
    if (_disposed) return;
    await stop();

    final formattedSteps = <String>[];
    if (rawSteps.isNotEmpty) {
      for (var i = 0; i < rawSteps.length; i++) {
        final formatted = formatStepForSpeech(i, rawSteps[i]);
        if (formatted.isNotEmpty) {
          formattedSteps.add(formatted);
        }
      }
    } else if (fallbackMessage != null && fallbackMessage.trim().isNotEmpty) {
      formattedSteps.add(fallbackMessage.trim());
    }

    if (formattedSteps.isEmpty) return;

    _steps = formattedSteps;
    _currentStepIndex = 0;
    _state = VoicePlaybackState.playing;
    final sessionId = ++_speechSessionId;
    notifyListeners();

    _speakLoop(sessionId);
  }

  Future<void> _speakLoop(int sessionId) async {
    while (_state == VoicePlaybackState.playing &&
        _currentStepIndex < _steps.length &&
        !_disposed &&
        sessionId == _speechSessionId) {
      final textToSpeak = _steps[_currentStepIndex];

      try {
        await _tts.speak(textToSpeak);
      } catch (e) {
        debugPrint('GuidanceVoiceService speak error: $e');
      }

      if (_disposed ||
          sessionId != _speechSessionId ||
          _state != VoicePlaybackState.playing) {
        break;
      }

      if (_currentStepIndex + 1 < _steps.length) {
        _currentStepIndex++;
        notifyListeners();
        await _delayBetweenSteps(const Duration(milliseconds: 650));
      } else {
        // Reached the end of all indications
        _state = VoicePlaybackState.stopped;
        _currentStepIndex = 0;
        notifyListeners();
        break;
      }
    }
  }

  Future<void> _delayBetweenSteps(Duration duration) {
    final completer = Completer<void>();
    _delayTimer?.cancel();
    _delayTimer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  /// Pauses voice reading at the current step.
  Future<void> pause() async {
    _delayTimer?.cancel();
    _delayTimer = null;
    if (_state != VoicePlaybackState.playing) return;
    _speechSessionId++;
    _state = VoicePlaybackState.paused;
    try {
      await _tts.stop();
    } catch (_) {}
    notifyListeners();
  }

  /// Resumes voice reading from the paused step.
  Future<void> resume() async {
    _delayTimer?.cancel();
    _delayTimer = null;
    if (_state != VoicePlaybackState.paused || _steps.isEmpty) return;
    _state = VoicePlaybackState.playing;
    final sessionId = ++_speechSessionId;
    notifyListeners();
    _speakLoop(sessionId);
  }

  /// Stops voice reading and resets progress to step 1.
  Future<void> stop() async {
    _delayTimer?.cancel();
    _delayTimer = null;
    _speechSessionId++;
    final wasActive = _state != VoicePlaybackState.stopped || _currentStepIndex != 0;
    _state = VoicePlaybackState.stopped;
    _currentStepIndex = 0;
    try {
      await _tts.stop();
    } catch (_) {}
    if (wasActive && !_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _delayTimer?.cancel();
    _delayTimer = null;
    _speechSessionId++;
    _state = VoicePlaybackState.stopped;
    try {
      _tts.stop();
    } catch (_) {}
    super.dispose();
  }
}
