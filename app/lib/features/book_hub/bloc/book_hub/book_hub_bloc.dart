import 'package:bible_reading_app/core/constants/bible_books.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_event.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookHubBloc extends Bloc<BookHubEvent, BookHubState> {
  BookHubBloc() : super(const BookHubState()) {
    on<BookHubStarted>(_onStarted);
    on<BookHubReadingModeSelected>(_onReadingModeSelected);
  }

  void _onStarted(
    BookHubStarted event,
    Emitter<BookHubState> emit,
  ) {
    final book = BibleBooks.byId(event.bookId);
    if (book == null) {
      emit(
        state.copyWith(
          status: BookHubStatus.error,
          errorMessage: 'unknown_book',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: BookHubStatus.loaded,
        book: book,
        clearSelectedMode: true,
      ),
    );
  }

  void _onReadingModeSelected(
    BookHubReadingModeSelected event,
    Emitter<BookHubState> emit,
  ) {
    emit(state.copyWith(selectedMode: event.mode));
  }
}
