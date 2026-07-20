import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:dartz/dartz.dart';
import 'package:bible_reading_app/core/errors/failure.dart';

abstract class RecordingRepository {
  Future<Either<Failure, bool>> exists(RecordingRef ref);

  Future<Either<Failure, String>> getFilePath(RecordingRef ref);

  Future<Either<Failure, void>> saveRecording({
    required RecordingRef ref,
    required String sourceFilePath,
  });

  Future<Either<Failure, void>> deleteRecording(RecordingRef ref);

  Future<Either<Failure, String>> tempRecordingPath(RecordingRef ref);
}
