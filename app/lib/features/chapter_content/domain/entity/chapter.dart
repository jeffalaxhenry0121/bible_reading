import 'package:bible_reading_app/features/chapter_content/domain/entity/story_unit.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/verse.dart';
import 'package:equatable/equatable.dart';

class ChapterTitle extends Equatable {
  const ChapterTitle({required this.en, required this.ko});

  final String en;
  final String ko;

  @override
  List<Object?> get props => [en, ko];
}

class Chapter extends Equatable {
  const Chapter({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.title,
    required this.summaryKo,
    required this.verses,
    required this.storyUnits,
    this.closingKo,
  });

  final String id;
  final String bookId;
  final int chapter;
  final ChapterTitle title;
  final String summaryKo;
  final String? closingKo;
  final List<Verse> verses;
  final List<StoryUnit> storyUnits;

  @override
  List<Object?> get props => [
        id,
        bookId,
        chapter,
        title,
        summaryKo,
        closingKo,
        verses,
        storyUnits,
      ];
}
