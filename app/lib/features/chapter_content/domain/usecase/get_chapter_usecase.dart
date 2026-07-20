import 'package:bible_reading_app/core/errors/failure.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/repository/chapter_repository.dart';
import 'package:dartz/dartz.dart';

class GetChapterUseCase {
  const GetChapterUseCase(this._repository);

  final ChapterRepository _repository;

  Future<Either<Failure, Chapter>> call((String bookId, int chapter) params) {
    return _repository.getChapter(params.$1, params.$2);
  }
}
