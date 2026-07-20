import 'package:bible_reading_app/features/chapter_content/domain/entity/chapter.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/story_unit.dart';
import 'package:bible_reading_app/features/story_reader/enum/story_reader_status.dart';
import 'package:equatable/equatable.dart';

export 'package:bible_reading_app/features/story_reader/enum/story_reader_status.dart';

class StoryReaderState extends Equatable {
  const StoryReaderState({
    this.status = StoryReaderStatus.initial,
    this.chapter,
    this.currentIndex = 0,
    this.errorMessage,
  });

  final StoryReaderStatus status;
  final Chapter? chapter;
  final int currentIndex;
  final String? errorMessage;

  StoryUnit? get currentStory {
    final c = chapter;
    if (c == null || c.storyUnits.isEmpty) return null;
    final index = currentIndex.clamp(0, c.storyUnits.length - 1);
    return c.storyUnits[index];
  }

  bool get canGoPrevious => currentIndex > 0;

  bool get canGoNext {
    final c = chapter;
    if (c == null || c.storyUnits.isEmpty) return false;
    return currentIndex < c.storyUnits.length - 1;
  }

  StoryReaderState copyWith({
    StoryReaderStatus? status,
    Chapter? chapter,
    int? currentIndex,
    String? errorMessage,
  }) {
    return StoryReaderState(
      status: status ?? this.status,
      chapter: chapter ?? this.chapter,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, chapter, currentIndex, errorMessage];
}
