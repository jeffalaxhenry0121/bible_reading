import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';

sealed class ReaderAudioEvent {
  const ReaderAudioEvent();
}

final class ReaderAudioPageBound extends ReaderAudioEvent {
  const ReaderAudioPageBound({
    required this.bookId,
    required this.chapter,
    required this.mode,
    required this.pageId,
  });

  final String bookId;
  final int chapter;
  final ReadingContentMode mode;
  final String pageId;
}

final class ReaderAudioLocaleChanged extends ReaderAudioEvent {
  const ReaderAudioLocaleChanged(this.locale);

  final RecordingLocale locale;
}

final class ReaderAudioPlayPressed extends ReaderAudioEvent {
  const ReaderAudioPlayPressed();
}

final class ReaderAudioPausePressed extends ReaderAudioEvent {
  const ReaderAudioPausePressed();
}

final class ReaderAudioRecordStartPressed extends ReaderAudioEvent {
  const ReaderAudioRecordStartPressed();
}

final class ReaderAudioRecordStopPressed extends ReaderAudioEvent {
  const ReaderAudioRecordStopPressed();
}
