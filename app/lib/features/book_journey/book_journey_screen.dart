import 'package:bible_reading_app/core/di/injection_container.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_bloc.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_event.dart';
import 'package:bible_reading_app/features/book_journey/bloc/book_journey/book_journey_state.dart';
import 'package:bible_reading_app/features/book_journey/widgets/book_journey_empty_view.dart';
import 'package:bible_reading_app/features/book_journey/widgets/book_journey_error_view.dart';
import 'package:bible_reading_app/features/book_journey/widgets/book_journey_loading_view.dart';
import 'package:bible_reading_app/features/book_journey/widgets/journey_map.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BookJourneyScreen extends StatelessWidget {
  const BookJourneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookJourneyBloc>()..add(const BookJourneyStarted()),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text('feature.bookJourney.title'.tr()),
        ),
        body: BlocBuilder<BookJourneyBloc, BookJourneyState>(
          builder: (context, state) {
            return switch (state.status) {
              BookJourneyStatus.initial ||
              BookJourneyStatus.loading =>
                const BookJourneyLoadingView(),
              BookJourneyStatus.error => BookJourneyErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context
                      .read<BookJourneyBloc>()
                      .add(const BookJourneyStarted()),
                ),
              BookJourneyStatus.loaded when state.books.isEmpty =>
                const BookJourneyEmptyView(),
              BookJourneyStatus.loaded => JourneyMap(
                  books: state.books,
                  currentBookId: state.currentBookId,
                  onBookTap: (bookId) {
                    context
                        .read<BookJourneyBloc>()
                        .add(BookJourneyBookSelected(bookId));
                    context.push('/books/$bookId');
                  },
                ),
            };
          },
        ),
      ),
    );
  }
}
