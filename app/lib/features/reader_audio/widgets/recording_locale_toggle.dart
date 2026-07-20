import 'package:bible_reading_app/features/reader_audio/enum/recording_locale.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class RecordingLocaleToggle extends StatelessWidget {
  const RecordingLocaleToggle({
    super.key,
    required this.locale,
    required this.onChanged,
  });

  final RecordingLocale locale;
  final ValueChanged<RecordingLocale> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<RecordingLocale>(
      segments: [
        ButtonSegment(
          value: RecordingLocale.ko,
          label: Text('feature.audio.localeKo'.tr()),
        ),
        ButtonSegment(
          value: RecordingLocale.en,
          label: Text('feature.audio.localeEn'.tr()),
        ),
      ],
      selected: {locale},
      onSelectionChanged: (selected) => onChanged(selected.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
