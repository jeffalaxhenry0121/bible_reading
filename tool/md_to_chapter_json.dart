// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

/// asset/md/{book}/{book}_{chapter}.md → app/assets/bible/{book}/chapter_{n}.json
void main(List<String> args) {
  final mdPath = args.isNotEmpty
      ? args[0]
      : 'asset/md/genesis/genesis_1.md';
  final outPath = args.length > 1
      ? args[1]
      : 'app/assets/bible/genesis/chapter_1.json';

  final md = File(mdPath).readAsStringSync();
  final chapter = parseChapterMarkdown(md, mdPath);
  final json = JsonEncoder.withIndent('  ').convert(chapter);

  File(outPath).createSync(recursive: true);
  File(outPath).writeAsStringSync('$json\n');
  print(
    'Wrote $outPath '
    '(${chapter['verses'].length} verses, '
    '${chapter['storyUnits'].length} stories)',
  );
}

Map<String, dynamic> parseChapterMarkdown(String md, String sourcePath) {
  final fileName = sourcePath.split('/').last;
  final match = RegExp(r'^(\w+)_(\d+)\.md$').firstMatch(fileName);
  if (match == null) {
    throw FormatException('Expected {bookId}_{chapter}.md, got $fileName');
  }
  final bookId = match.group(1)!;
  final chapterNumber = int.parse(match.group(2)!);

  final storyMarker = md.indexOf('# 스토리 단위');
  final verseSection = storyMarker >= 0 ? md.substring(0, storyMarker) : md;
  final storySection = storyMarker >= 0 ? md.substring(storyMarker) : '';

  final lines = verseSection.split('\n');
  final titleLine = lines.firstWhere((l) => l.startsWith('# '));
  final titleMatch = RegExp(r'^# (.+?) — (.+)$').firstMatch(titleLine);
  final titleEn = titleMatch?.group(1)?.trim() ?? titleLine.substring(2);
  final titleKo = titleMatch?.group(2)?.trim() ?? '';

  final firstHr = lines.indexOf('---');
  final summaryKo = lines
      .sublist(1, firstHr)
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .join('\n');

  String? closingKo;
  for (final line in lines.reversed) {
    if (line.startsWith('*') &&
        line.endsWith('*') &&
        line.length > 2 &&
        !line.startsWith('*(')) {
      closingKo = line.substring(1, line.length - 1);
      break;
    }
  }

  final verses = _parseVerses(lines, firstHr);
  final storyUnits = storySection.isEmpty
      ? <Map<String, dynamic>>[]
      : _parseStoryUnits(storySection, verses);

  return {
    'schemaVersion': 2,
    'id': '${bookId}_$chapterNumber',
    'bookId': bookId,
    'chapter': chapterNumber,
    'revision': 2,
    'title': {'en': titleEn, 'ko': titleKo},
    'summaryKo': summaryKo,
    if (closingKo != null) 'closingKo': closingKo,
    'verses': verses,
    'storyUnits': storyUnits,
  };
}

List<Map<String, dynamic>> _parseVerses(List<String> lines, int firstHr) {
  final verses = <Map<String, dynamic>>[];
  final verseHeader = RegExp(r'^## (\d+)절$');
  var i = firstHr + 1;

  while (i < lines.length) {
    final header = verseHeader.firstMatch(lines[i].trim());
    if (header == null) {
      i++;
      continue;
    }
    final number = int.parse(header.group(1)!);
    i++;

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    String english = '';
    if (i < lines.length && lines[i].startsWith('**') && lines[i].endsWith('**')) {
      english = lines[i].substring(2, lines[i].length - 2);
      i++;
    }

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    final translationLines = <String>[];
    while (i < lines.length &&
        lines[i].trim().isNotEmpty &&
        !lines[i].startsWith('|') &&
        !lines[i].startsWith('*(') &&
        !lines[i].startsWith('---') &&
        !verseHeader.hasMatch(lines[i].trim()) &&
        !lines[i].startsWith('*') &&
        !lines[i].startsWith('#')) {
      translationLines.add(lines[i].trim());
      i++;
    }
    final translationKo = translationLines.join('\n');

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    final vocabulary = <Map<String, String>>[];
    if (i < lines.length && lines[i].startsWith('*(')) {
      i++;
    } else if (i < lines.length && lines[i].startsWith('|')) {
      i += 2;
      while (i < lines.length && lines[i].startsWith('|')) {
        final cells = lines[i]
            .split('|')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .toList();
        if (cells.length >= 2) {
          vocabulary.add({'english': cells[0], 'meaningKo': cells[1]});
        }
        i++;
      }
    }

    verses.add({
      'number': number,
      'english': english,
      'translationKo': translationKo,
      'vocabulary': vocabulary,
    });

    while (i < lines.length && lines[i].trim() != '---') i++;
    if (i < lines.length && lines[i].trim() == '---') i++;
  }

  return verses;
}

List<Map<String, dynamic>> _parseStoryUnits(
  String storySection,
  List<Map<String, dynamic>> verses,
) {
  final units = <Map<String, dynamic>>[];
  final storyHeader = RegExp(r'^## 스토리: (.+)$');
  final lines = storySection.split('\n');
  var i = 0;

  while (i < lines.length) {
    final header = storyHeader.firstMatch(lines[i].trim());
    if (header == null) {
      i++;
      continue;
    }
    final titleKo = header.group(1)!.trim();
    i++;

    var id = '';
    var order = units.length;
    var titleEn = '';
    var verseStart = 1;
    var verseEnd = 1;

    while (i < lines.length &&
        lines[i].trim().startsWith('<!--') &&
        lines[i].trim().endsWith('-->')) {
      final meta = lines[i].trim();
      if (meta.contains('id:')) {
        id = _metaValue(meta, 'id');
      } else if (meta.contains('order:')) {
        order = int.parse(_metaValue(meta, 'order'));
      } else if (meta.contains('titleEn:')) {
        titleEn = _metaValue(meta, 'titleEn');
      } else if (meta.contains('verses:')) {
        final range = _metaValue(meta, 'verses').split('-');
        verseStart = int.parse(range[0]);
        verseEnd = int.parse(range.length > 1 ? range[1] : range[0]);
      }
      i++;
    }

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    var summaryKo = '';
    if (i < lines.length && lines[i].trim().startsWith('>')) {
      summaryKo = lines[i].trim().substring(1).trim();
      i++;
    }

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    var narrativeEn = '';
    if (i < lines.length &&
        lines[i].startsWith('**') &&
        lines[i].endsWith('**')) {
      narrativeEn = lines[i].substring(2, lines[i].length - 2);
      i++;
    }

    while (i < lines.length && lines[i].trim().isEmpty) i++;

    final narrativeLines = <String>[];
    while (i < lines.length &&
        lines[i].trim().isNotEmpty &&
        !lines[i].startsWith('---') &&
        !storyHeader.hasMatch(lines[i].trim())) {
      narrativeLines.add(lines[i].trim());
      i++;
    }
    final narrativeKo = narrativeLines.join('\n');

    final vocabulary = _aggregateVocabulary(verses, verseStart, verseEnd);

    units.add({
      'id': id.isEmpty ? 'story_${units.length}' : id,
      'order': order,
      'titleKo': titleKo,
      'titleEn': titleEn,
      'summaryKo': summaryKo,
      'narrativeKo': narrativeKo,
      if (narrativeEn.isNotEmpty) 'narrativeEn': narrativeEn,
      'verseRange': {'start': verseStart, 'end': verseEnd},
      'vocabulary': vocabulary,
    });

    while (i < lines.length && lines[i].trim() != '---') i++;
    if (i < lines.length && lines[i].trim() == '---') i++;
  }

  units.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
  return units;
}

String _metaValue(String line, String key) {
  final pattern = RegExp('$key:\\s*(.+?)\\s*-->');
  return pattern.firstMatch(line)?.group(1)?.trim() ?? '';
}

List<Map<String, String>> _aggregateVocabulary(
  List<Map<String, dynamic>> verses,
  int start,
  int end,
) {
  final seen = <String>{};
  final result = <Map<String, String>>[];

  for (final verse in verses) {
    final number = verse['number'] as int;
    if (number < start || number > end) continue;
    for (final entry in verse['vocabulary'] as List) {
      final map = Map<String, String>.from(entry as Map);
      final key = map['english']!;
      if (seen.add(key)) {
        result.add(map);
      }
    }
  }
  return result;
}
