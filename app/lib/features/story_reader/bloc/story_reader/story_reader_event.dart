sealed class StoryReaderEvent {
  const StoryReaderEvent();
}

final class StoryReaderStarted extends StoryReaderEvent {
  const StoryReaderStarted({required this.bookId, required this.chapter});

  final String bookId;
  final int chapter;
}

final class StoryReaderNextPage extends StoryReaderEvent {
  const StoryReaderNextPage();
}

final class StoryReaderPreviousPage extends StoryReaderEvent {
  const StoryReaderPreviousPage();
}
