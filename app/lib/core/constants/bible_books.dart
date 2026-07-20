import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';

/// 1차 여정에 올릴 성경 책 목록 (가까운 곳 → 먼 산 순).
abstract final class BibleBooks {
  static const String genesisId = 'genesis';

  static const List<JourneyBook> journeyBooks = [
    JourneyBook(
      id: genesisId,
      englishName: 'Genesis',
      koreanName: '창세기',
    ),
    JourneyBook(
      id: 'exodus',
      englishName: 'Exodus',
      koreanName: '출애굽기',
    ),
    JourneyBook(
      id: 'leviticus',
      englishName: 'Leviticus',
      koreanName: '레위기',
    ),
    JourneyBook(
      id: 'numbers',
      englishName: 'Numbers',
      koreanName: '민수기',
    ),
    JourneyBook(
      id: 'deuteronomy',
      englishName: 'Deuteronomy',
      koreanName: '신명기',
    ),
    JourneyBook(
      id: 'joshua',
      englishName: 'Joshua',
      koreanName: '여호수아',
    ),
    JourneyBook(
      id: 'judges',
      englishName: 'Judges',
      koreanName: '사사기',
    ),
  ];

  static JourneyBook? byId(String id) {
    for (final book in journeyBooks) {
      if (book.id == id) return book;
    }
    return null;
  }
}
