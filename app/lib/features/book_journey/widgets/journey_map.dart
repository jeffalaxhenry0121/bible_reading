import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_fireflies.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_footprint_path.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_mountain_backdrop.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_river_background.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_stone.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_stone_layout.dart';
import 'package:flutter/material.dart';

/// 스크롤 가능한 디딤돌 여정 맵.
///
/// 첫 프레임에 아래쪽(창세기)으로 스크롤해 가까운 곳부터 보이게 한다.
class JourneyMap extends StatefulWidget {
  const JourneyMap({
    super.key,
    required this.books,
    required this.currentBookId,
    required this.onBookTap,
  });

  final List<JourneyBook> books;
  final String currentBookId;
  final ValueChanged<String> onBookTap;

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final canvasHeight =
        JourneyStoneLayout.heightForBookCount(widget.books.length);
    final layout = JourneyStoneLayout(
      books: widget.books,
      canvasWidth: width,
      canvasHeight: canvasHeight,
    );

    return SingleChildScrollView(
      controller: _scrollController,
      child: SizedBox(
        width: width,
        height: canvasHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: JourneyRiverBackground(isDark: isDark),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: canvasHeight * 0.4,
              child: JourneyMountainBackdrop(isDark: isDark),
            ),
            if (isDark)
              const Positioned.fill(
                child: JourneyFireflies(),
              ),
            for (var i = 0; i < widget.books.length - 1; i++)
              JourneyFootprintPath(
                start: layout.centerForIndex(i),
                end: layout.centerForIndex(i + 1),
                pathIndex: i,
              ),
            for (var i = 0; i < widget.books.length; i++)
              Positioned(
                left: layout.rectForIndex(i).left,
                top: layout.rectForIndex(i).top,
                child: JourneyStone(
                  book: widget.books[i],
                  onTap: () => widget.onBookTap(widget.books[i].id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
