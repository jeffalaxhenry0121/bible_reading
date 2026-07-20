import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/story_unit.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/verse.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/vocab_entry.dart';

class ChapterModel {
  ChapterModel({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.titleEn,
    required this.titleKo,
    required this.summaryKo,
    required this.verses,
    required this.storyUnits,
    this.closingKo,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      chapter: json['chapter'] as int,
      titleEn: (json['title'] as Map)['en'] as String,
      titleKo: (json['title'] as Map)['ko'] as String,
      summaryKo: json['summaryKo'] as String,
      closingKo: json['closingKo'] as String?,
      verses: (json['verses'] as List)
          .map((v) => VerseModel.fromJson(v as Map<String, dynamic>))
          .toList(),
      storyUnits: (json['storyUnits'] as List)
          .map((s) => StoryUnitModel.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String bookId;
  final int chapter;
  final String titleEn;
  final String titleKo;
  final String summaryKo;
  final String? closingKo;
  final List<VerseModel> verses;
  final List<StoryUnitModel> storyUnits;

  Chapter toEntity() {
    return Chapter(
      id: id,
      bookId: bookId,
      chapter: chapter,
      title: ChapterTitle(en: titleEn, ko: titleKo),
      summaryKo: summaryKo,
      closingKo: closingKo,
      verses: verses.map((v) => v.toEntity()).toList(),
      storyUnits: storyUnits.map((s) => s.toEntity()).toList(),
    );
  }
}

class VerseModel {
  VerseModel({
    required this.number,
    required this.english,
    required this.translationKo,
    required this.vocabulary,
  });

  factory VerseModel.fromJson(Map<String, dynamic> json) {
    return VerseModel(
      number: json['number'] as int,
      english: json['english'] as String,
      translationKo: json['translationKo'] as String,
      vocabulary: (json['vocabulary'] as List)
          .map((v) => VocabEntryModel.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  final int number;
  final String english;
  final String translationKo;
  final List<VocabEntryModel> vocabulary;

  Verse toEntity() {
    return Verse(
      number: number,
      english: english,
      translationKo: translationKo,
      vocabulary: vocabulary.map((v) => v.toEntity()).toList(),
    );
  }
}

class StoryUnitModel {
  StoryUnitModel({
    required this.id,
    required this.order,
    required this.titleKo,
    required this.titleEn,
    required this.summaryKo,
    required this.narrativeKo,
    required this.verseStart,
    required this.verseEnd,
    required this.vocabulary,
    this.narrativeEn,
  });

  factory StoryUnitModel.fromJson(Map<String, dynamic> json) {
    final range = json['verseRange'] as Map<String, dynamic>;
    return StoryUnitModel(
      id: json['id'] as String,
      order: json['order'] as int,
      titleKo: json['titleKo'] as String,
      titleEn: json['titleEn'] as String,
      summaryKo: json['summaryKo'] as String,
      narrativeKo: json['narrativeKo'] as String,
      narrativeEn: json['narrativeEn'] as String?,
      verseStart: range['start'] as int,
      verseEnd: range['end'] as int,
      vocabulary: (json['vocabulary'] as List)
          .map((v) => VocabEntryModel.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final int order;
  final String titleKo;
  final String titleEn;
  final String summaryKo;
  final String narrativeKo;
  final String? narrativeEn;
  final int verseStart;
  final int verseEnd;
  final List<VocabEntryModel> vocabulary;

  StoryUnit toEntity() {
    return StoryUnit(
      id: id,
      order: order,
      titleKo: titleKo,
      titleEn: titleEn,
      summaryKo: summaryKo,
      narrativeKo: narrativeKo,
      narrativeEn: narrativeEn,
      verseRange: VerseRange(start: verseStart, end: verseEnd),
      vocabulary: vocabulary.map((v) => v.toEntity()).toList(),
    );
  }
}

class VocabEntryModel {
  VocabEntryModel({required this.english, required this.meaningKo});

  factory VocabEntryModel.fromJson(Map<String, dynamic> json) {
    return VocabEntryModel(
      english: json['english'] as String,
      meaningKo: json['meaningKo'] as String,
    );
  }

  final String english;
  final String meaningKo;

  VocabEntry toEntity() {
    return VocabEntry(english: english, meaningKo: meaningKo);
  }
}
