import 'package:bible_reading_app/features/chapter_content/domain/usecase/get_chapter_usecase.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_event.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerseReaderBloc extends Bloc<VerseReaderEvent, VerseReaderState> {
  VerseReaderBloc({required this._getChapterUseCase})
      : super(const VerseReaderState()) {
    on<VerseReaderStarted>(_onStarted);
    on<VerseReaderNextPage>(_onNext);
    on<VerseReaderPreviousPage>(_onPrevious);
  }

  final GetChapterUseCase _getChapterUseCase;

  Future<void> _onStarted(
    VerseReaderStarted event,
    Emitter<VerseReaderState> emit,
  ) async {
    emit(state.copyWith(status: VerseReaderStatus.loading));

    final result = await _getChapterUseCase((event.bookId, event.chapter));

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: VerseReaderStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (chapter) => emit(
        state.copyWith(
          status: VerseReaderStatus.loaded,
          chapter: chapter,
          currentIndex: 0,
        ),
      ),
    );
  }

  void _onNext(VerseReaderNextPage event, Emitter<VerseReaderState> emit) {
    if (!state.canGoNext) return;
    emit(state.copyWith(currentIndex: state.currentIndex + 1));
  }

  void _onPrevious(
    VerseReaderPreviousPage event,
    Emitter<VerseReaderState> emit,
  ) {
    if (!state.canGoPrevious) return;
    emit(state.copyWith(currentIndex: state.currentIndex - 1));
  }
}
