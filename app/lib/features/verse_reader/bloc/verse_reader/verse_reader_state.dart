import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/verse.dart';
import 'package:bible_reading_app/features/verse_reader/enum/verse_reader_status.dart';
import 'package:equatable/equatable.dart';

export 'package:bible_reading_app/features/verse_reader/enum/verse_reader_status.dart';

class VerseReaderState extends Equatable {
  const VerseReaderState({
    this.status = VerseReaderStatus.initial,
    this.chapter,
    this.currentIndex = 0,
    this.errorMessage,
  });

  final VerseReaderStatus status;
  final Chapter? chapter;
  final int currentIndex;
  final String? errorMessage;

  Verse? get currentVerse {
    final c = chapter;
    if (c == null || c.verses.isEmpty) return null;
    final index = currentIndex.clamp(0, c.verses.length - 1);
    return c.verses[index];
  }

  bool get canGoPrevious => currentIndex > 0;

  bool get canGoNext {
    final c = chapter;
    if (c == null || c.verses.isEmpty) return false;
    return currentIndex < c.verses.length - 1;
  }

  VerseReaderState copyWith({
    VerseReaderStatus? status,
    Chapter? chapter,
    int? currentIndex,
    String? errorMessage,
  }) {
    return VerseReaderState(
      status: status ?? this.status,
      chapter: chapter ?? this.chapter,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, chapter, currentIndex, errorMessage];
}
