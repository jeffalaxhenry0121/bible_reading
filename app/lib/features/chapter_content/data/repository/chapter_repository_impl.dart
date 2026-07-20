import 'dart:convert';

import 'package:bible_reading_app/core/errors/failure.dart';
import 'package:bible_reading_app/features/chapter_content/data/datasource/chapter_local_datasource.dart';
import 'package:bible_reading_app/features/chapter_content/data/model/chapter_model.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/repository/chapter_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';

class ChapterRepositoryImpl implements ChapterRepository {
  ChapterRepositoryImpl({required this._localDataSource});

  final ChapterLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, Chapter>> getChapter(
    String bookId,
    int chapter,
  ) async {
    try {
      final raw = await _localDataSource.loadChapterJson(bookId, chapter);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Right(ChapterModel.fromJson(json).toEntity());
    } on PlatformException {
      return Left(
        ChapterNotFoundFailure('$bookId chapter $chapter not found'),
      );
    } on FormatException catch (e) {
      return Left(AssetParseFailure('JSON parse error: ${e.message}'));
    } catch (e) {
      return Left(AssetLoadFailure('Failed to load chapter: $e'));
    }
  }
}
