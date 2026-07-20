import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reader_audio_phase.dart';
import 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';
import 'package:equatable/equatable.dart';

export 'package:bible_reading_app/features/reader_audio/enum/reader_audio_phase.dart';
export 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';

class ReaderAudioState extends Equatable {
  const ReaderAudioState({
    this.phase = ReaderAudioPhase.idle,
    this.locale = RecordingLocale.ko,
    this.currentRef,
    this.hasRecording = false,
    this.errorMessage,
  });

  final ReaderAudioPhase phase;
  final RecordingLocale locale;
  final RecordingRef? currentRef;
  final bool hasRecording;
  final String? errorMessage;

  ReaderAudioState copyWith({
    ReaderAudioPhase? phase,
    RecordingLocale? locale,
    RecordingRef? currentRef,
    bool? hasRecording,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReaderAudioState(
      phase: phase ?? this.phase,
      locale: locale ?? this.locale,
      currentRef: currentRef ?? this.currentRef,
      hasRecording: hasRecording ?? this.hasRecording,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        phase,
        locale,
        currentRef,
        hasRecording,
        errorMessage,
      ];
}
