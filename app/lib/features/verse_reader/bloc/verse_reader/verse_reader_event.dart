sealed class VerseReaderEvent {
  const VerseReaderEvent();
}

final class VerseReaderStarted extends VerseReaderEvent {
  const VerseReaderStarted({required this.bookId, required this.chapter});

  final String bookId;
  final int chapter;
}

final class VerseReaderNextPage extends VerseReaderEvent {
  const VerseReaderNextPage();
}

final class VerseReaderPreviousPage extends VerseReaderEvent {
  const VerseReaderPreviousPage();
}
