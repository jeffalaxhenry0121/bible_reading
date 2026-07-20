import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// 절별·스토리 리더 공통 prev / audio / next 페이지 네비게이션.
class ReaderPagerBar extends StatelessWidget {
  const ReaderPagerBar({
    super.key,
    required this.pageLabel,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.center,
  });

  final String pageLabel;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget center;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pageLabel,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: canGoPrevious ? onPrevious : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text('common.previous'.tr()),
                  ),
                ),
                const SizedBox(width: 12),
                center,
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: canGoNext ? onNext : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text('common.next'.tr()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
