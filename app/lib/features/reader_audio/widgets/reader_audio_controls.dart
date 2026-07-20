import 'package:bible_reading_app/features/reader_audio/widgets/recording_locale_toggle.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_bloc.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_event.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// prev/next 사이 재생·녹음 컨트롤.
class ReaderAudioControls extends StatelessWidget {
  const ReaderAudioControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderAudioBloc, ReaderAudioState>(
      builder: (context, state) {
        final isRecording = state.phase == ReaderAudioPhase.recording;
        final isPlaying = state.phase == ReaderAudioPhase.playing;

        IconData icon;
        VoidCallback? onPressed;
        Color? backgroundColor;

        if (isRecording) {
          icon = Icons.stop_rounded;
          backgroundColor = Theme.of(context).colorScheme.error;
          onPressed = () => context
              .read<ReaderAudioBloc>()
              .add(const ReaderAudioRecordStopPressed());
        } else if (isPlaying) {
          icon = Icons.pause_rounded;
          onPressed = () => context
              .read<ReaderAudioBloc>()
              .add(const ReaderAudioPlayPressed());
        } else if (state.hasRecording) {
          icon = Icons.play_arrow_rounded;
          onPressed = () => context
              .read<ReaderAudioBloc>()
              .add(const ReaderAudioPlayPressed());
        } else {
          icon = Icons.mic_rounded;
          onPressed = () => context
              .read<ReaderAudioBloc>()
              .add(const ReaderAudioRecordStartPressed());
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RecordingLocaleToggle(
              locale: state.locale,
              onChanged: (locale) => context
                  .read<ReaderAudioBloc>()
                  .add(ReaderAudioLocaleChanged(locale)),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: isRecording
                  ? 'feature.audio.stopRecord'.tr()
                  : isPlaying
                      ? 'feature.audio.pause'.tr()
                      : state.hasRecording
                          ? 'feature.audio.play'.tr()
                          : 'feature.audio.record'.tr(),
              child: Material(
                color: backgroundColor ??
                    Theme.of(context).colorScheme.primaryContainer,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  onLongPress: state.hasRecording && !isRecording
                      ? () => context
                          .read<ReaderAudioBloc>()
                          .add(const ReaderAudioRecordStartPressed())
                      : null,
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(icon, size: 32),
                  ),
                ),
              ),
            ),
            if (state.hasRecording && !isRecording) ...[
              const SizedBox(height: 4),
              Text(
                'feature.audio.holdToRerecord'.tr(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5),
                    ),
              ),
            ],
          ],
        );
      },
    );
  }
}
