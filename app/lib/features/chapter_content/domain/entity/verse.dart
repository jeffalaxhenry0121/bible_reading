import 'package:bible_reading_app/features/chapter_content/domain/entity/vocab_entry.dart';
import 'package:equatable/equatable.dart';

class Verse extends Equatable {
  const Verse({
    required this.number,
    required this.english,
    required this.translationKo,
    required this.vocabulary,
  });

  final int number;
  final String english;
  final String translationKo;
  final List<VocabEntry> vocabulary;

  @override
  List<Object?> get props => [number, english, translationKo, vocabulary];
}
