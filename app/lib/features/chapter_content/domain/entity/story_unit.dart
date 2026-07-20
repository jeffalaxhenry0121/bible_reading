import 'package:bible_reading_app/features/chapter_content/domain/entity/vocab_entry.dart';
import 'package:equatable/equatable.dart';

class VerseRange extends Equatable {
  const VerseRange({required this.start, required this.end});

  final int start;
  final int end;

  @override
  List<Object?> get props => [start, end];
}

class StoryUnit extends Equatable {
  const StoryUnit({
    required this.id,
    required this.order,
    required this.titleKo,
    required this.titleEn,
    required this.summaryKo,
    required this.narrativeKo,
    required this.verseRange,
    required this.vocabulary,
    this.narrativeEn,
  });

  final String id;
  final int order;
  final String titleKo;
  final String titleEn;
  final String summaryKo;
  final String narrativeKo;
  final String? narrativeEn;
  final VerseRange verseRange;
  final List<VocabEntry> vocabulary;

  @override
  List<Object?> get props => [
        id,
        order,
        titleKo,
        titleEn,
        summaryKo,
        narrativeKo,
        narrativeEn,
        verseRange,
        vocabulary,
      ];
}
