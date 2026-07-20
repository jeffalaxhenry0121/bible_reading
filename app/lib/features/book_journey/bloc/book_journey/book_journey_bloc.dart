import 'package:bible_reading_app/core/constants/bible_books.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_event.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookJourneyBloc extends Bloc<BookJourneyEvent, BookJourneyState> {
  BookJourneyBloc() : super(const BookJourneyState()) {
    on<BookJourneyStarted>(_onStarted);
    on<BookJourneyBookSelected>(_onBookSelected);
  }

  void _onStarted(
    BookJourneyStarted event,
    Emitter<BookJourneyState> emit,
  ) {
    emit(state.copyWith(status: BookJourneyStatus.loading));
    emit(
      state.copyWith(
        status: BookJourneyStatus.loaded,
        books: BibleBooks.journeyBooks,
        // 진행도 영속화 전까지 창세기를 현재 위치로 고정한다.
        currentBookId: BibleBooks.genesisId,
        clearSelectedBookId: true,
      ),
    );
  }

  void _onBookSelected(
    BookJourneyBookSelected event,
    Emitter<BookJourneyState> emit,
  ) {
    emit(state.copyWith(selectedBookId: event.bookId));
  }
}
