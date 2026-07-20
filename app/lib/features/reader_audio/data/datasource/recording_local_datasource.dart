abstract class RecordingLocalDataSource {
  Future<String> getRecordingsDirectory();

  Future<Map<String, dynamic>> readManifest();

  Future<void> writeManifest(Map<String, dynamic> manifest);

  Future<bool> fileExists(String fileName);

  Future<String> filePath(String fileName);

  Future<void> copyFile(String sourcePath, String fileName);

  Future<void> deleteFile(String fileName);

  Future<String> tempFilePath(String clipId);
}
