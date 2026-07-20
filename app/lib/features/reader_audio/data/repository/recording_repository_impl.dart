import 'package:bible_reading_app/core/errors/failure.dart';
import 'package:bible_reading_app/features/reader_audio/data/datasource/recording_local_datasource.dart';
import 'package:bible_reading_app/features/reader_audio/domain/entity/recording_ref.dart';
import 'package:bible_reading_app/features/reader_audio/domain/repository/recording_repository.dart';
import 'package:dartz/dartz.dart';

class RecordingRepositoryImpl implements RecordingRepository {
  RecordingRepositoryImpl({required this.localDataSource});

  final RecordingLocalDataSource localDataSource;

  @override
  Future<Either<Failure, bool>> exists(RecordingRef ref) async {
    try {
      final exists = await localDataSource.fileExists(ref.fileName);
      return Right(exists);
    } catch (e) {
      return Left(AssetLoadFailure('Recording check failed: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> getFilePath(RecordingRef ref) async {
    try {
      final exists = await localDataSource.fileExists(ref.fileName);
      if (!exists) {
        return Left(ChapterNotFoundFailure('Recording not found: ${ref.clipId}'));
      }
      return Right(await localDataSource.filePath(ref.fileName));
    } catch (e) {
      return Left(AssetLoadFailure('Recording path failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveRecording({
    required RecordingRef ref,
    required String sourceFilePath,
  }) async {
    try {
      await localDataSource.copyFile(sourceFilePath, ref.fileName);

      final manifest = await localDataSource.readManifest();
      final clips = Map<String, dynamic>.from(
        manifest['clips'] as Map<String, dynamic>? ?? {},
      );
      clips[ref.clipId] = {
        'clipId': ref.clipId,
        'fileName': ref.fileName,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      manifest['clips'] = clips;
      manifest['schemaVersion'] = 1;
      await localDataSource.writeManifest(manifest);
      return const Right(null);
    } catch (e) {
      return Left(AssetLoadFailure('Recording save failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecording(RecordingRef ref) async {
    try {
      await localDataSource.deleteFile(ref.fileName);
      final manifest = await localDataSource.readManifest();
      final clips = Map<String, dynamic>.from(
        manifest['clips'] as Map<String, dynamic>? ?? {},
      );
      clips.remove(ref.clipId);
      manifest['clips'] = clips;
      await localDataSource.writeManifest(manifest);
      return const Right(null);
    } catch (e) {
      return Left(AssetLoadFailure('Recording delete failed: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> tempRecordingPath(RecordingRef ref) async {
    try {
      return Right(await localDataSource.tempFilePath(ref.clipId));
    } catch (e) {
      return Left(AssetLoadFailure('Temp path failed: $e'));
    }
  }
}
