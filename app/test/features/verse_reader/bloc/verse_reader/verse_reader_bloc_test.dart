import 'package:bloc_test/bloc_test.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_bloc.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_event.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bible_reading_app/core/errors/failure.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/verse.dart';
import 'package:bible_reading_app/features/chapter_content/domain/usecase/get_chapter_usecase.dart';
import 'package:dartz/dartz.dart';

class MockGetChapterUseCase extends Mock implements GetChapterUseCase {}

void main() {
  late MockGetChapterUseCase mockUseCase;

  final tChapter = Chapter(
    id: 'genesis_1',
    bookId: 'genesis',
    chapter: 1,
    title: const ChapterTitle(en: 'Genesis 1', ko: '창세기 1장'),
    summaryKo: 'summary',
    verses: const [
      Verse(number: 1, english: 'e1', translationKo: 'k1', vocabulary: []),
      Verse(number: 2, english: 'e2', translationKo: 'k2', vocabulary: []),
    ],
    storyUnits: const [],
  );

  setUp(() {
    mockUseCase = MockGetChapterUseCase();
  });

  blocTest<VerseReaderBloc, VerseReaderState>(
    'NextPage → currentIndex 증가',
    build: () => VerseReaderBloc(getChapterUseCase: mockUseCase),
    seed: () => VerseReaderState(
      status: VerseReaderStatus.loaded,
      chapter: tChapter,
      currentIndex: 0,
    ),
    act: (bloc) => bloc.add(const VerseReaderNextPage()),
    expect: () => [
      VerseReaderState(
        status: VerseReaderStatus.loaded,
        chapter: tChapter,
        currentIndex: 1,
      ),
    ],
  );

  blocTest<VerseReaderBloc, VerseReaderState>(
    'Started 실패 → error',
    setUp: () => when(() => mockUseCase(('genesis', 1)))
        .thenAnswer((_) async => const Left(AssetLoadFailure('fail'))),
    build: () => VerseReaderBloc(getChapterUseCase: mockUseCase),
    act: (bloc) =>
        bloc.add(const VerseReaderStarted(bookId: 'genesis', chapter: 1)),
    expect: () => [
      const VerseReaderState(status: VerseReaderStatus.loading),
      const VerseReaderState(
        status: VerseReaderStatus.error,
        errorMessage: 'fail',
      ),
    ],
  );
}
