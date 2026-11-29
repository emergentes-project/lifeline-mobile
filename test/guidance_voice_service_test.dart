import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lifeline_mobile/features/consultation/data/ai/guidance_voice_service.dart';
import 'package:lifeline_mobile/features/consultation/presentation/widgets/guidance_voice_control.dart';
import 'package:lifeline_mobile/core/presentation/wireframe_components.dart';

class FakeFlutterTts extends FlutterTts {
  final List<String> spokenTexts = [];
  bool isSpeaking = false;
  bool isStopped = false;
  String currentLanguage = '';
  double currentRate = 0.5;
  double currentVolume = 1.0;
  double currentPitch = 1.0;

  @override
  Future<dynamic> setLanguage(String language) async {
    currentLanguage = language;
    return 1;
  }

  @override
  Future<dynamic> setSpeechRate(double rate) async {
    currentRate = rate;
    return 1;
  }

  @override
  Future<dynamic> setVolume(double volume) async {
    currentVolume = volume;
    return 1;
  }

  @override
  Future<dynamic> setPitch(double pitch) async {
    currentPitch = pitch;
    return 1;
  }

  @override
  Future<dynamic> awaitSpeakCompletion(bool awaitCompletion) async {
    return 1;
  }

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    isSpeaking = true;
    isStopped = false;
    spokenTexts.add(text);
    return 1;
  }

  @override
  Future<dynamic> stop() async {
    isSpeaking = false;
    isStopped = true;
    return 1;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GuidanceVoiceService Unit Tests', () {
    test('formatStepForSpeech formats titles and descriptions clearly', () {
      expect(
        GuidanceVoiceService.formatStepForSpeech(
          0,
          'Lavar la herida: usa agua limpia y jabón neutro.',
        ),
        'Paso 1. Lavar la herida. usa agua limpia y jabón neutro.',
      );

      expect(
        GuidanceVoiceService.formatStepForSpeech(
          1,
          'Comprobar la respiración.',
        ),
        'Paso 2. Comprobar la respiración.',
      );

      expect(
        GuidanceVoiceService.formatStepForSpeech(
          2,
          '1. Inmovilizar la zona: no intentes acomodar el hueso.',
        ),
        'Paso 3. Inmovilizar la zona. no intentes acomodar el hueso.',
      );
    });

    test('is non-intrusive by default (stopped and quiet)', () {
      final fakeTts = FakeFlutterTts();
      final service = GuidanceVoiceService(tts: fakeTts);
      addTearDown(service.dispose);

      expect(service.state, VoicePlaybackState.stopped);
      expect(service.isPlaying, isFalse);
      expect(service.isPaused, isFalse);
      expect(service.isStopped, isTrue);
      expect(fakeTts.spokenTexts, isEmpty);
    });

    test('start speaks steps and transitions state', () async {
      final fakeTts = FakeFlutterTts();
      final service = GuidanceVoiceService(tts: fakeTts);
      addTearDown(service.dispose);

      final steps = [
        'Lavar la herida: con agua tibia.',
        'Cubrir con gasa estéril.',
      ];

      await service.start(steps);
      expect(service.totalSteps, 2);
      expect(fakeTts.spokenTexts, isNotEmpty);
      expect(
        fakeTts.spokenTexts.first,
        contains('Paso 1. Lavar la herida.'),
      );
    });

    test('pause and resume control playback flow', () async {
      final fakeTts = FakeFlutterTts();
      final service = GuidanceVoiceService(tts: fakeTts);
      addTearDown(service.dispose);

      final steps = [
        'Paso inicial de emergencia',
        'Segundo paso importante',
      ];

      await service.start(steps);
      expect(service.isPlaying, isTrue);

      await service.pause();
      expect(service.isPaused, isTrue);
      expect(service.isPlaying, isFalse);

      await service.resume();
      expect(service.isPlaying, isTrue);

      await service.stop();
      expect(service.isStopped, isTrue);
      expect(service.currentStepIndex, 0);
    });
  });

  group('GuidanceVoiceControl Widget Tests', () {
    testWidgets('renders Iniciar lectura por voz button initially', (
      tester,
    ) async {
      final fakeTts = FakeFlutterTts();
      final service = GuidanceVoiceService(tts: fakeTts);
      addTearDown(service.dispose);

      const steps = [
        'Lavar la herida: con abundante agua.',
        'Presionar suavemente con un paño limpio.',
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuidanceVoiceControl(
              voiceService: service,
              steps: steps,
            ),
          ),
        ),
      );

      expect(find.text('Lectura en voz alta'), findsOneWidget);
      expect(find.text('Iniciar lectura por voz'), findsOneWidget);
      expect(find.text('Pausar'), findsNothing);
      expect(find.text('Detener'), findsNothing);
    });

    testWidgets('tapping Iniciar lectura por voz starts playback and shows controls', (
      tester,
    ) async {
      final fakeTts = FakeFlutterTts();
      final service = GuidanceVoiceService(tts: fakeTts);
      addTearDown(service.dispose);

      const steps = [
        'Lavar la herida: con abundante agua.',
        'Presionar suavemente con un paño limpio.',
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuidanceVoiceControl(
              voiceService: service,
              steps: steps,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Iniciar lectura por voz'));
      await tester.pump();

      expect(service.isPlaying, isTrue);
      expect(find.text('Lectura en curso'), findsOneWidget);
      expect(find.text('Pausar'), findsOneWidget);
      expect(find.text('Detener'), findsOneWidget);

      // Tap Pausar
      await tester.tap(find.text('Pausar'));
      await tester.pump();

      expect(service.isPaused, isTrue);
      expect(find.text('Lectura pausada'), findsOneWidget);
      expect(find.text('Reanudar'), findsOneWidget);
      expect(find.text('Detener'), findsOneWidget);

      // Tap Detener
      await tester.tap(find.text('Detener'));
      await tester.pump();

      expect(service.isStopped, isTrue);
      expect(find.text('Iniciar lectura por voz'), findsOneWidget);
    });

    testWidgets('StepCard reflects isSpeaking active visual state', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StepCard(
              number: 1,
              title: 'Lavar la herida',
              description: 'Usa agua limpia',
              isSpeaking: true,
            ),
          ),
        ),
      );

      expect(find.text('Dictando'), findsOneWidget);
      expect(find.text('Lavar la herida'), findsOneWidget);
      expect(find.text('Usa agua limpia'), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    });
  });
}
