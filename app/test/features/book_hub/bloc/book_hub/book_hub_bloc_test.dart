import 'package:bible_reading_app/core/constants/bible_books.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_bloc.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_event.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookHubBloc', () {
    blocTest<BookHubBloc, BookHubState>(
      'BookHubStarted(genesis) → loaded + 창세기 책',
      build: BookHubBloc.new,
      act: (bloc) => bloc.add(const BookHubStarted('genesis')),
      expect: () => [
        BookHubState(
          status: BookHubStatus.loaded,
          book: BibleBooks.byId('genesis'),
        ),
      ],
    );

    blocTest<BookHubBloc, BookHubState>(
      '알 수 없는 bookId → error',
      build: BookHubBloc.new,
      act: (bloc) => bloc.add(const BookHubStarted('unknown')),
      expect: () => [
        const BookHubState(
          status: BookHubStatus.error,
          errorMessage: 'unknown_book',
        ),
      ],
    );

    blocTest<BookHubBloc, BookHubState>(
      'ReadingModeSelected → selectedMode 갱신',
      build: BookHubBloc.new,
      seed: () => BookHubState(
        status: BookHubStatus.loaded,
        book: BibleBooks.byId('genesis'),
      ),
      act: (bloc) => bloc.add(
        const BookHubReadingModeSelected(ReadingMode.storyUnit),
      ),
      expect: () => [
        BookHubState(
          status: BookHubStatus.loaded,
          book: BibleBooks.byId('genesis'),
          selectedMode: ReadingMode.storyUnit,
        ),
      ],
    );
  });
}
