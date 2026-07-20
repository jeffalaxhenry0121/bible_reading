import 'dart:convert';
import 'dart:io';

import 'package:bible_reading_app/features/chapter_content/data/model/chapter_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('genesis chapter_1.json parses 31 verses and 9 stories', () {
    final raw = File('assets/bible/genesis/chapter_1.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final chapter = ChapterModel.fromJson(json).toEntity();

    expect(chapter.verses.length, 31);
    expect(chapter.storyUnits.length, 9);
    expect(chapter.storyUnits.first.summaryKo, isNotEmpty);
    expect(chapter.storyUnits.first.narrativeKo, isNotEmpty);
    expect(chapter.verses.first.vocabulary, isNotEmpty);
  });
}
