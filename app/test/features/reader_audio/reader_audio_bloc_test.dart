import 'package:bloc_test/bloc_test.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_bloc.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_event.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_state.dart';
import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:bible_reading_app/features/reader_audio/domain/repository/recording_repository.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';

class MockRecordingRepository extends Mock implements RecordingRepository {}

class MockAudioRecorder extends Mock implements AudioRecorder {}

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late MockRecordingRepository mockRepository;
  late MockAudioRecorder mockRecorder;
  late MockAudioPlayer mockPlayer;

  setUpAll(() {
    registerFallbackValue(
      const RecordingRef(
        bookId: 'genesis',
        chapter: 1,
        mode: ReadingContentMode.verse,
        pageId: '1',
        locale: RecordingLocale.ko,
      ),
    );
    registerFallbackValue(const RecordConfig());
  });

  setUp(() {
    mockRepository = MockRecordingRepository();
    mockRecorder = MockAudioRecorder();
    mockPlayer = MockAudioPlayer();

    when(() => mockPlayer.playerStateStream).thenAnswer((_) => const Stream.empty());
    when(() => mockPlayer.stop()).thenAnswer((_) async {});
    when(() => mockPlayer.dispose()).thenAnswer((_) async {});
    when(() => mockRecorder.isRecording()).thenAnswer((_) async => false);
    when(() => mockRecorder.dispose()).thenAnswer((_) async {});
  });

  blocTest<ReaderAudioBloc, ReaderAudioState>(
    'PageBound → hasRecording true when exists',
    setUp: () {
      when(() => mockRepository.exists(any())).thenAnswer(
        (_) async => const Right(true),
      );
    },
    build: () => ReaderAudioBloc(
      recordingRepository: mockRepository,
      recorder: mockRecorder,
      player: mockPlayer,
    ),
    act: (bloc) => bloc.add(
      const ReaderAudioPageBound(
        bookId: 'genesis',
        chapter: 1,
        mode: ReadingContentMode.verse,
        pageId: '1',
      ),
    ),
    expect: () => [
      ReaderAudioState(
        currentRef: const RecordingRef(
          bookId: 'genesis',
          chapter: 1,
          mode: ReadingContentMode.verse,
          pageId: '1',
          locale: RecordingLocale.ko,
        ),
        hasRecording: true,
      ),
    ],
  );
}
