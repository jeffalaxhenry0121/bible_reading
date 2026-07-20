import 'package:bible_reading_app/features/book_hub/enum/book_hub_status.dart';
import 'package:bible_reading_app/features/book_hub/enum/reading_mode.dart';
import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';
import 'package:equatable/equatable.dart';

export 'package:bible_reading_app/features/book_hub/enum/book_hub_status.dart';
export 'package:bible_reading_app/features/book_hub/enum/reading_mode.dart';

class BookHubState extends Equatable {
  const BookHubState({
    this.status = BookHubStatus.initial,
    this.book,
    this.selectedMode,
    this.errorMessage,
  });

  final BookHubStatus status;
  final JourneyBook? book;
  final ReadingMode? selectedMode;
  final String? errorMessage;

  BookHubState copyWith({
    BookHubStatus? status,
    JourneyBook? book,
    ReadingMode? selectedMode,
    String? errorMessage,
    bool clearSelectedMode = false,
  }) {
    return BookHubState(
      status: status ?? this.status,
      book: book ?? this.book,
      selectedMode:
          clearSelectedMode ? null : (selectedMode ?? this.selectedMode),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, book, selectedMode, errorMessage];
}
