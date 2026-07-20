import 'dart:ui';

import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';

/// 지그재그 디딤돌 좌표를 계산한다.
///
/// y=0이 캔버스 맨 위(먼 산), y가 클수록 아래(가까운 곳)다.
/// 책 목록 인덱스 0(창세기)이 가장 아래에 놓인다.
class JourneyStoneLayout {
  const JourneyStoneLayout({
    required this.books,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  final List<JourneyBook> books;
  final double canvasWidth;
  final double canvasHeight;

  static const double stoneWidth = 168;
  static const double stoneHeight = 88;
  static const double verticalGap = 140;
  static const double topPadding = 180;
  static const double bottomPadding = 120;

  /// 스크롤 가능한 전체 캔버스 높이.
  static double heightForBookCount(int count) {
    if (count == 0) return 600;
    return topPadding + bottomPadding + (count - 1) * verticalGap + stoneHeight;
  }

  Offset centerForIndex(int index) {
    final fromBottom = books.length - 1 - index;
    final y = topPadding + fromBottom * verticalGap + stoneHeight / 2;
    // 짝수 인덱스(창세기 포함)는 왼쪽, 홀수는 오른쪽.
    final isLeft = index.isEven;
    final x = isLeft ? canvasWidth * 0.28 : canvasWidth * 0.72;
    return Offset(x, y);
  }

  Rect rectForIndex(int index) {
    final center = centerForIndex(index);
    return Rect.fromCenter(
      center: center,
      width: stoneWidth,
      height: stoneHeight,
    );
  }
}
