import 'package:bible_reading_app/core/di/injection_container.dart';
import 'package:bible_reading_app/core/widgets/reader_pager_bar.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_bloc.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_state.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_event.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:bible_reading_app/features/reader_audio/widgets/reader_audio_controls.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_bloc.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_event.dart';
import 'package:bible_reading_app/features/verse_reader/bloc/verse_reader/verse_reader_state.dart';
import 'package:bible_reading_app/features/verse_reader/widgets/verse_page_view.dart';
import 'package:bible_reading_app/features/verse_reader/widgets/verse_reader_error_view.dart';
import 'package:bible_reading_app/features/verse_reader/widgets/verse_reader_loading_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class VerseReaderScreen extends StatelessWidget {
  const VerseReaderScreen({
    super.key,
    required this.bookId,
    required this.chapter,
  });

  final String bookId;
  final int chapter;

  void _bindAudioPage(BuildContext context, VerseReaderState state) {
    final verse = state.currentVerse;
    if (verse == null) return;
    context.read<ReaderAudioBloc>().add(
          ReaderAudioPageBound(
            bookId: bookId,
            chapter: chapter,
            mode: ReadingContentMode.verse,
            pageId: '${verse.number}',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<VerseReaderBloc>()
            ..add(VerseReaderStarted(bookId: bookId, chapter: chapter)),
        ),
        BlocProvider(create: (_) => sl<ReaderAudioBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<VerseReaderBloc, VerseReaderState>(
            listenWhen: (previous, current) =>
                current.status == VerseReaderStatus.loaded &&
                (previous.currentIndex != current.currentIndex ||
                    previous.status != current.status),
            listener: _bindAudioPage,
          ),
          BlocListener<ReaderAudioBloc, ReaderAudioState>(
            listenWhen: (previous, current) =>
                current.errorMessage != null &&
                current.errorMessage != previous.errorMessage,
            listener: (context, state) {
              final message = state.errorMessage == 'microphone_permission_denied'
                  ? 'feature.audio.permissionDenied'.tr()
                  : state.errorMessage!;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
              );
            },
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'common.back'.tr(),
              onPressed: () => context.pop(),
            ),
            title: Text('feature.bookHub.verseModeTitle'.tr()),
          ),
          body: BlocBuilder<VerseReaderBloc, VerseReaderState>(
            builder: (context, state) {
              return switch (state.status) {
                VerseReaderStatus.initial ||
                VerseReaderStatus.loading =>
                  const VerseReaderLoadingView(),
                VerseReaderStatus.error => VerseReaderErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context.read<VerseReaderBloc>().add(
                          VerseReaderStarted(bookId: bookId, chapter: chapter),
                        ),
                  ),
                VerseReaderStatus.loaded when state.currentVerse == null =>
                  Center(child: Text('common.error'.tr())),
                VerseReaderStatus.loaded => Column(
                    children: [
                      Expanded(
                        child: VersePageView(verse: state.currentVerse!),
                      ),
                      ReaderPagerBar(
                        pageLabel: 'feature.reader.verseProgress'.tr(
                          args: [
                            '${state.currentIndex + 1}',
                            '${state.chapter!.verses.length}',
                          ],
                        ),
                        canGoPrevious: state.canGoPrevious,
                        canGoNext: state.canGoNext,
                        onPrevious: () => context
                            .read<VerseReaderBloc>()
                            .add(const VerseReaderPreviousPage()),
                        onNext: () => context
                            .read<VerseReaderBloc>()
                            .add(const VerseReaderNextPage()),
                        center: const ReaderAudioControls(),
                      ),
                    ],
                  ),
              };
            },
          ),
        ),
      ),
    );
  }
}
