enum RecordingLocale { ko, en }

extension RecordingLocaleX on RecordingLocale {
  String get code => switch (this) {
        RecordingLocale.ko => 'ko',
        RecordingLocale.en => 'en',
      };
}
