import 'package:bible_reading_app/features/chapter_content/data/datasource/chapter_local_datasource.dart';
import 'package:flutter/services.dart';

class ChapterLocalDataSourceImpl implements ChapterLocalDataSource {
  @override
  Future<String> loadChapterJson(String bookId, int chapter) {
    return rootBundle.loadString('assets/bible/$bookId/chapter_$chapter.json');
  }
}
