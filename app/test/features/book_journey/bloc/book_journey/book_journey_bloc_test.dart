import 'package:bible_reading_app/core/constants/bible_books.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_bloc.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_event.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookJourneyBloc', () {
    blocTest<BookJourneyBloc, BookJourneyState>(
      'BookJourneyStarted → loading 후 loaded, 창세기가 현재 위치',
      build: BookJourneyBloc.new,
      act: (bloc) => bloc.add(const BookJourneyStarted()),
      expect: () => [
        const BookJourneyState(status: BookJourneyStatus.loading),
        BookJourneyState(
          status: BookJourneyStatus.loaded,
          books: BibleBooks.journeyBooks,
          currentBookId: BibleBooks.genesisId,
        ),
      ],
    );

    blocTest<BookJourneyBloc, BookJourneyState>(
      'BookJourneyBookSelected → selectedBookId 갱신',
      build: BookJourneyBloc.new,
      seed: () => BookJourneyState(
        status: BookJourneyStatus.loaded,
        books: BibleBooks.journeyBooks,
        currentBookId: BibleBooks.genesisId,
      ),
      act: (bloc) => bloc.add(const BookJourneyBookSelected('exodus')),
      expect: () => [
        BookJourneyState(
          status: BookJourneyStatus.loaded,
          books: BibleBooks.journeyBooks,
          currentBookId: BibleBooks.genesisId,
          selectedBookId: 'exodus',
        ),
      ],
    );
  });
}
