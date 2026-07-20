import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_stone_layout.dart';
import 'package:flutter/material.dart';

/// 책 한 권을 나타내는 디딤돌.
class JourneyStone extends StatelessWidget {
  const JourneyStone({
    super.key,
    required this.book,
    required this.onTap,
  });

  static const String _stoneAsset = 'assets/image/didimdol.png';

  final JourneyBook book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${book.englishName}, ${book.koreanName}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: JourneyStoneLayout.stoneWidth,
          height: JourneyStoneLayout.stoneHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Image.asset(
                  _stoneAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                top: JourneyStoneLayout.stoneHeight * 0.1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      book.englishName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF3A2A18),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.koreanName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF4A3828),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
