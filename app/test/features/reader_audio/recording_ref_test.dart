import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('RecordingRef clipId 형식', () {
    const ref = RecordingRef(
      bookId: 'genesis',
      chapter: 1,
      mode: ReadingContentMode.verse,
      pageId: '3',
      locale: RecordingLocale.ko,
    );

    expect(ref.clipId, 'genesis_1_verse_3_ko');
    expect(ref.fileName, 'genesis_1_verse_3_ko.m4a');
  });
}
