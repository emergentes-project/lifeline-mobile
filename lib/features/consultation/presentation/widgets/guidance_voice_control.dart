import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/ai/guidance_voice_service.dart';

/// Accessible and non-intrusive voice guidance control widget for medical orientation.
/// Gives the user complete control over whether to listen to the steps aloud,
/// allowing hands-free attention during post-earthquake emergency care.
class GuidanceVoiceControl extends StatelessWidget {
  const GuidanceVoiceControl({
    super.key,
    required this.voiceService,
    required this.steps,
    this.fallbackMessage,
  });

  final GuidanceVoiceService voiceService;
  final List<String> steps;
  final String? fallbackMessage;

  bool get _hasContent =>
      steps.isNotEmpty ||
      (fallbackMessage != null && fallbackMessage!.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    if (!_hasContent) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: voiceService,
      builder: (context, _) {
        final isPlaying = voiceService.isPlaying;
        final isPaused = voiceService.isPaused;
        final isStopped = voiceService.isStopped;

        return Semantics(
          container: true,
          label: 'Control de lectura en voz alta de las indicaciones médicas',
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isPlaying ? const Color(0xFFF0FDFA) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPlaying ? AppTheme.teal : AppTheme.borderLight,
                width: isPlaying ? 1.6 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isPlaying
                      ? AppTheme.teal.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and descriptive state
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPlaying
                            ? const Color(0xFFCCFBF1)
                            : isPaused
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFF1F5F9),
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.volume_up_rounded
                            : isPaused
                            ? Icons.pause_rounded
                            : Icons.record_voice_over_outlined,
                        color: isPlaying
                            ? AppTheme.teal
                            : isPaused
                            ? const Color(0xFFD97706)
                            : AppTheme.slate,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                isPlaying
                                    ? 'Lectura en curso'
                                    : isPaused
                                    ? 'Lectura pausada'
                                    : 'Lectura en voz alta',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontHeading,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.slate,
                                ),
                              ),
                              if (isPlaying || isPaused) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPlaying
                                        ? AppTheme.teal
                                        : const Color(0xFFD97706),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Paso ${voiceService.currentStepIndex + 1}/${voiceService.totalSteps}',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontHeading,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isPlaying
                                ? 'Dictando indicaciones para que atiendas sin mirar la pantalla.'
                                : isPaused
                                ? 'Pausado en el paso ${voiceService.currentStepIndex + 1}. Toca para continuar.'
                                : 'Escucha las indicaciones paso a paso sin mirar la pantalla durante la atención.',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontBody,
                              fontSize: 12.5,
                              color: AppTheme.slateMuted,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Action buttons based on state
                if (isStopped)
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.teal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => voiceService.start(
                        steps,
                        fallbackMessage: fallbackMessage,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: const Text(
                        'Iniciar lectura por voz',
                        style: TextStyle(
                          fontFamily: AppTheme.fontHeading,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else if (isPlaying)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppTheme.teal,
                                width: 1.4,
                              ),
                              foregroundColor: AppTheme.teal,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: voiceService.pause,
                            icon: const Icon(Icons.pause_rounded, size: 20),
                            label: const Text(
                              'Pausar',
                              style: TextStyle(
                                fontFamily: AppTheme.fontHeading,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppTheme.borderLight,
                                width: 1.2,
                              ),
                              foregroundColor: AppTheme.slate,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: voiceService.stop,
                            icon: const Icon(Icons.stop_rounded, size: 20),
                            label: const Text(
                              'Detener',
                              style: TextStyle(
                                fontFamily: AppTheme.fontHeading,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else if (isPaused)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.teal,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: voiceService.resume,
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 22,
                            ),
                            label: const Text(
                              'Reanudar',
                              style: TextStyle(
                                fontFamily: AppTheme.fontHeading,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppTheme.borderLight,
                                width: 1.2,
                              ),
                              foregroundColor: AppTheme.slate,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: voiceService.stop,
                            icon: const Icon(Icons.stop_rounded, size: 20),
                            label: const Text(
                              'Detener',
                              style: TextStyle(
                                fontFamily: AppTheme.fontHeading,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
