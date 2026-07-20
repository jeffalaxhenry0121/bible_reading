import 'dart:async';

import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_event.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_state.dart';
import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:bible_reading_app/features/reader_audio/domain/repository/recording_repository.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

class ReaderAudioBloc extends Bloc<ReaderAudioEvent, ReaderAudioState> {
  ReaderAudioBloc({
    required this.recordingRepository,
    AudioRecorder? recorder,
    AudioPlayer? player,
  })  : _recorder = recorder ?? AudioRecorder(),
        _player = player ?? AudioPlayer(),
        super(const ReaderAudioState()) {
    on<ReaderAudioPageBound>(_onPageBound);
    on<ReaderAudioLocaleChanged>(_onLocaleChanged);
    on<ReaderAudioPlayPressed>(_onPlayPressed);
    on<ReaderAudioPausePressed>(_onPausePressed);
    on<ReaderAudioRecordStartPressed>(_onRecordStartPressed);
    on<ReaderAudioRecordStopPressed>(_onRecordStopPressed);

    _playerSubscription = _player.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        add(const ReaderAudioPausePressed());
      }
    });
  }

  final RecordingRepository recordingRepository;
  final AudioRecorder _recorder;
  final AudioPlayer _player;
  late final StreamSubscription<PlayerState> _playerSubscription;

  String? _boundBookId;
  int? _boundChapter;
  ReadingContentMode? _boundMode;
  String? _boundPageId;

  RecordingRef get _currentRef {
    return RecordingRef(
      bookId: _boundBookId ?? '',
      chapter: _boundChapter ?? 0,
      mode: _boundMode ?? ReadingContentMode.verse,
      pageId: _boundPageId ?? '',
      locale: state.locale,
    );
  }

  Future<void> _onPageBound(
    ReaderAudioPageBound event,
    Emitter<ReaderAudioState> emit,
  ) async {
    await _cancelActiveAudio(emit);

    _boundBookId = event.bookId;
    _boundChapter = event.chapter;
    _boundMode = event.mode;
    _boundPageId = event.pageId;

    final ref = _currentRef;
    final existsResult = await recordingRepository.exists(ref);

    existsResult.fold(
      (failure) => emit(
        state.copyWith(
          phase: ReaderAudioPhase.idle,
          currentRef: ref,
          hasRecording: false,
          errorMessage: failure.message,
        ),
      ),
      (hasRecording) => emit(
        state.copyWith(
          phase: ReaderAudioPhase.idle,
          currentRef: ref,
          hasRecording: hasRecording,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onLocaleChanged(
    ReaderAudioLocaleChanged event,
    Emitter<ReaderAudioState> emit,
  ) async {
    if (_boundPageId == null) {
      emit(state.copyWith(locale: event.locale));
      return;
    }

    emit(state.copyWith(locale: event.locale));
    await _cancelActiveAudio(emit);

    final ref = _currentRef;
    final existsResult = await recordingRepository.exists(ref);
    existsResult.fold(
      (failure) => emit(
        state.copyWith(
          currentRef: ref,
          hasRecording: false,
          errorMessage: failure.message,
        ),
      ),
      (hasRecording) => emit(
        state.copyWith(
          currentRef: ref,
          hasRecording: hasRecording,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onPlayPressed(
    ReaderAudioPlayPressed event,
    Emitter<ReaderAudioState> emit,
  ) async {
    if (state.currentRef == null) return;

    if (state.phase == ReaderAudioPhase.playing) {
      await _player.pause();
      emit(state.copyWith(phase: ReaderAudioPhase.idle));
      return;
    }

    final pathResult =
        await recordingRepository.getFilePath(state.currentRef!);
    await pathResult.fold(
      (failure) async {
        emit(state.copyWith(errorMessage: failure.message));
      },
      (path) async {
        await _player.setFilePath(path);
        await _player.play();
        emit(state.copyWith(phase: ReaderAudioPhase.playing, clearError: true));
      },
    );
  }

  Future<void> _onPausePressed(
    ReaderAudioPausePressed event,
    Emitter<ReaderAudioState> emit,
  ) async {
    await _player.stop();
    if (state.phase == ReaderAudioPhase.playing) {
      emit(state.copyWith(phase: ReaderAudioPhase.idle));
    }
  }

  Future<void> _onRecordStartPressed(
    ReaderAudioRecordStartPressed event,
    Emitter<ReaderAudioState> emit,
  ) async {
    if (state.currentRef == null) return;

    final granted = await _requestMicPermission();
    if (!granted) {
      emit(state.copyWith(errorMessage: 'microphone_permission_denied'));
      return;
    }

    await _player.stop();

    final ref = state.currentRef!;
    final tempResult = await recordingRepository.tempRecordingPath(ref);
    final tempPath = tempResult.fold((_) => null, (path) => path);
    if (tempPath == null) return;

    if (!await _recorder.hasPermission()) return;

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: tempPath,
    );

    emit(
      state.copyWith(
        phase: ReaderAudioPhase.recording,
        clearError: true,
      ),
    );
  }

  Future<void> _onRecordStopPressed(
    ReaderAudioRecordStopPressed event,
    Emitter<ReaderAudioState> emit,
  ) async {
    if (state.phase != ReaderAudioPhase.recording || state.currentRef == null) {
      return;
    }

    final tempPath = await _recorder.stop();
    if (tempPath == null) {
      emit(state.copyWith(phase: ReaderAudioPhase.idle));
      return;
    }

    final saveResult = await recordingRepository.saveRecording(
      ref: state.currentRef!,
      sourceFilePath: tempPath,
    );

    saveResult.fold(
      (failure) => emit(
        state.copyWith(
          phase: ReaderAudioPhase.idle,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          phase: ReaderAudioPhase.idle,
          hasRecording: true,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _cancelActiveAudio(Emitter<ReaderAudioState> emit) async {
    await _player.stop();
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    if (state.phase != ReaderAudioPhase.idle) {
      emit(state.copyWith(phase: ReaderAudioPhase.idle));
    }
  }

  Future<bool> _requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  @override
  Future<void> close() async {
    await _playerSubscription.cancel();
    await _player.stop();
    await _recorder.dispose();
    await _player.dispose();
    return super.close();
  }
}
