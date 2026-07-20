import 'package:equatable/equatable.dart';

class RecordingClipMeta extends Equatable {
  const RecordingClipMeta({
    required this.clipId,
    required this.fileName,
    required this.updatedAt,
  });

  final String clipId;
  final String fileName;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [clipId, fileName, updatedAt];
}
