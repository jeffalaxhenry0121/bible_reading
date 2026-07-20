import 'package:bible_reading_app/features/book_hub/enum/reading_mode.dart';

sealed class BookHubEvent {
  const BookHubEvent();
}

final class BookHubStarted extends BookHubEvent {
  const BookHubStarted(this.bookId);

  final String bookId;
}

final class BookHubReadingModeSelected extends BookHubEvent {
  const BookHubReadingModeSelected(this.mode);

  final ReadingMode mode;
}
