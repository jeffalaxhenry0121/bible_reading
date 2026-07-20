import 'package:bible_reading_app/core/di/injection_container.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_bloc.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_event.dart';
import 'package:bible_reading_app/features/book_hub/bloc/book_hub/book_hub_state.dart';
import 'package:bible_reading_app/features/book_hub/widgets/book_hub_body.dart';
import 'package:bible_reading_app/features/book_hub/widgets/book_hub_error_view.dart';
import 'package:bible_reading_app/features/book_hub/widgets/book_hub_loading_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BookHubScreen extends StatelessWidget {
  const BookHubScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookHubBloc>()..add(BookHubStarted(bookId)),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'common.back'.tr(),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          title: Text('feature.bookHub.title'.tr()),
        ),
        body: BlocBuilder<BookHubBloc, BookHubState>(
          builder: (context, state) {
            return switch (state.status) {
              BookHubStatus.initial => const BookHubLoadingView(),
              BookHubStatus.error => BookHubErrorView(
                  onBack: () => context.go('/'),
                ),
              BookHubStatus.loaded when state.book == null =>
                BookHubErrorView(onBack: () => context.go('/')),
              BookHubStatus.loaded => BookHubBody(state: state),
            };
          },
        ),
      ),
    );
  }
}
