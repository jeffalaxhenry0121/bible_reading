enum ReadingContentMode { verse, story }

extension ReadingContentModeX on ReadingContentMode {
  String get code => switch (this) {
        ReadingContentMode.verse => 'verse',
        ReadingContentMode.story => 'story',
      };
}
