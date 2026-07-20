import 'package:bible_reading_app/core/errors/failure.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:dartz/dartz.dart';

abstract class ChapterRepository {
  Future<Either<Failure, Chapter>> getChapter(String bookId, int chapter);
}
