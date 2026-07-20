import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_bloc.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_bloc.dart';
import 'package:bible_reading_app/features/chapter_content/data/datasource/chapter_local_datasource.dart';
import 'package:bible_reading_app/features/chapter_content/data/datasource/chapter_local_datasource_impl.dart';
import 'package:bible_reading_app/features/chapter_content/data/repository/chapter_repository_impl.dart';
import 'package:bible_reading_app/features/chapter_content/domain/repository/chapter_repository.dart';
import 'package:bible_reading_app/features/chapter_content/domain/usecase/get_chapter_usecase.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_bloc.dart';
import 'package:bible_reading_app/features/reader_audio/data/datasource/recording_local_datasource.dart';
import 'package:bible_reading_app/features/reader_audio/data/datasource/recording_local_datasource_impl.dart';
import 'package:bible_reading_app/features/reader_audio/data/repository/recording_repository_impl.dart';
import 'package:bible_reading_app/features/reader_audio/domain/repository/recording_repository.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_bloc.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_bloc.dart';
import 'package:get_it/get_it.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<ChapterLocalDataSource>(
    ChapterLocalDataSourceImpl.new,
  );
  sl.registerLazySingleton<ChapterRepository>(
    () => ChapterRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetChapterUseCase(sl()));

  sl.registerLazySingleton<RecordingLocalDataSource>(
    RecordingLocalDataSourceImpl.new,
  );
  sl.registerLazySingleton<RecordingRepository>(
    () => RecordingRepositoryImpl(localDataSource: sl()),
  );

  sl.registerFactory(BookJourneyBloc.new);
  sl.registerFactory(BookHubBloc.new);
  sl.registerFactory(() => VerseReaderBloc(getChapterUseCase: sl()));
  sl.registerFactory(() => StoryReaderBloc(getChapterUseCase: sl()));
  sl.registerFactory(() => ReaderAudioBloc(recordingRepository: sl()));
}
