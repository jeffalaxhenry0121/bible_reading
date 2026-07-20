sealed class BookJourneyEvent {
  const BookJourneyEvent();
}

final class BookJourneyStarted extends BookJourneyEvent {
  const BookJourneyStarted();
}

final class BookJourneyBookSelected extends BookJourneyEvent {
  const BookJourneyBookSelected(this.bookId);

  final String bookId;
}
