import 'package:bible_reading_app/core/theme/app_theme.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_bloc.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_event.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_state.dart';
import 'package:bible_reading_app/features/book_hub/widgets/book_hub_header.dart';
import 'package:bible_reading_app/features/book_hub/widgets/reading_mode_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BookHubBody extends StatelessWidget {
  const BookHubBody({super.key, required this.state});

  final BookHubState state;

  @override
  Widget build(BuildContext context) {
    final book = state.book!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            BookHubHeader(book: book),
            const SizedBox(height: 36),
            ReadingModeCard(
              title: 'feature.bookHub.verseModeTitle'.tr(),
              subtitle: 'feature.bookHub.verseModeSubtitle'.tr(),
              icon: Icons.menu_book_rounded,
              color: JourneyColors.dayRiverDeep,
              onTap: () {
                context.read<BookHubBloc>().add(
                      const BookHubReadingModeSelected(
                        ReadingMode.verseByVerse,
                      ),
                    );
                context.push('/books/${book.id}/verse');
              },
            ),
            const SizedBox(height: 20),
            ReadingModeCard(
              title: 'feature.bookHub.storyModeTitle'.tr(),
              subtitle: 'feature.bookHub.storyModeSubtitle'.tr(),
              icon: Icons.auto_stories_rounded,
              color: JourneyColors.nightRiver,
              onTap: () {
                context.read<BookHubBloc>().add(
                      const BookHubReadingModeSelected(ReadingMode.storyUnit),
                    );
                context.push('/books/${book.id}/story');
              },
            ),
          ],
        ),
      ),
    );
  }
}
