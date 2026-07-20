import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';
import 'package:equatable/equatable.dart';

/// 로컬 녹음 클립 하나를 가리키는 키.
///
/// 서버 전송 없이 기기 documents/recordings/ 에만 저장한다.
class RecordingRef extends Equatable {
  const RecordingRef({
    required this.bookId,
    required this.chapter,
    required this.mode,
    required this.pageId,
    required this.locale,
  });

  final String bookId;
  final int chapter;
  final ReadingContentMode mode;
  final String pageId;
  final RecordingLocale locale;

  String get clipId =>
      '${bookId}_${chapter}_${mode.code}_${pageId}_${locale.code}';

  String get fileName => '$clipId.m4a';

  @override
  List<Object?> get props => [bookId, chapter, mode, pageId, locale];
}
