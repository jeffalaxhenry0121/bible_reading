import 'package:bible_reading_app/features/chapter_content/domain/usecase/get_chapter_usecase.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_event.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StoryReaderBloc extends Bloc<StoryReaderEvent, StoryReaderState> {
  StoryReaderBloc({required this._getChapterUseCase})
      : super(const StoryReaderState()) {
    on<StoryReaderStarted>(_onStarted);
    on<StoryReaderNextPage>(_onNext);
    on<StoryReaderPreviousPage>(_onPrevious);
  }

  final GetChapterUseCase _getChapterUseCase;

  Future<void> _onStarted(
    StoryReaderStarted event,
    Emitter<StoryReaderState> emit,
  ) async {
    emit(state.copyWith(status: StoryReaderStatus.loading));

    final result = await _getChapterUseCase((event.bookId, event.chapter));

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StoryReaderStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (chapter) => emit(
        state.copyWith(
          status: StoryReaderStatus.loaded,
          chapter: chapter,
          currentIndex: 0,
        ),
      ),
    );
  }

  void _onNext(StoryReaderNextPage event, Emitter<StoryReaderState> emit) {
    if (!state.canGoNext) return;
    emit(state.copyWith(currentIndex: state.currentIndex + 1));
  }

  void _onPrevious(
    StoryReaderPreviousPage event,
    Emitter<StoryReaderState> emit,
  ) {
    if (!state.canGoPrevious) return;
    emit(state.copyWith(currentIndex: state.currentIndex - 1));
  }
}
