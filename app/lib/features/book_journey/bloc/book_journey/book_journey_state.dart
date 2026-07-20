import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';
import 'package:bible_reading_app/features/book_journey/enum/book_journey_status.dart';
import 'package:equatable/equatable.dart';

export 'package:bible_reading_app/features/book_journey/enum/book_journey_status.dart';

class BookJourneyState extends Equatable {
  const BookJourneyState({
    this.status = BookJourneyStatus.initial,
    this.books = const [],
    this.currentBookId = '',
    this.selectedBookId,
    this.errorMessage,
  });

  final BookJourneyStatus status;
  final List<JourneyBook> books;
  final String currentBookId;
  final String? selectedBookId;
  final String? errorMessage;

  BookJourneyState copyWith({
    BookJourneyStatus? status,
    List<JourneyBook>? books,
    String? currentBookId,
    String? selectedBookId,
    String? errorMessage,
    bool clearSelectedBookId = false,
  }) {
    return BookJourneyState(
      status: status ?? this.status,
      books: books ?? this.books,
      currentBookId: currentBookId ?? this.currentBookId,
      selectedBookId:
          clearSelectedBookId ? null : (selectedBookId ?? this.selectedBookId),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        books,
        currentBookId,
        selectedBookId,
        errorMessage,
      ];
}
