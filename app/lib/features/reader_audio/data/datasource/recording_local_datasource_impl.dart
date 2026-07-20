import 'dart:convert';
import 'dart:io';

import 'package:bible_reading_app/features/reader_audio/data/datasource/recording_local_datasource.dart';
import 'package:path_provider/path_provider.dart';

class RecordingLocalDataSourceImpl implements RecordingLocalDataSource {
  static const String _manifestFileName = 'manifest.json';

  @override
  Future<String> getRecordingsDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final recordingsDir = Directory('${dir.path}/recordings');
    if (!recordingsDir.existsSync()) {
      recordingsDir.createSync(recursive: true);
    }
    return recordingsDir.path;
  }

  Future<File> _manifestFile() async {
    final dir = await getRecordingsDirectory();
    return File('$dir/$_manifestFileName');
  }

  @override
  Future<Map<String, dynamic>> readManifest() async {
    final file = await _manifestFile();
    if (!file.existsSync()) {
      return {'schemaVersion': 1, 'clips': <String, dynamic>{}};
    }
    final raw = await file.readAsString();
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> writeManifest(Map<String, dynamic> manifest) async {
    final file = await _manifestFile();
    await file.writeAsString('${jsonEncode(manifest)}\n');
  }

  @override
  Future<bool> fileExists(String fileName) async {
    final dir = await getRecordingsDirectory();
    return File('$dir/$fileName').existsSync();
  }

  @override
  Future<String> filePath(String fileName) async {
    final dir = await getRecordingsDirectory();
    return '$dir/$fileName';
  }

  @override
  Future<void> copyFile(String sourcePath, String fileName) async {
    final target = await filePath(fileName);
    await File(sourcePath).copy(target);
  }

  @override
  Future<void> deleteFile(String fileName) async {
    final path = await filePath(fileName);
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<String> tempFilePath(String clipId) async {
    return filePath('${clipId}_temp.m4a');
  }
}
