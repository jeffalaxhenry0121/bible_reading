import 'package:bible_reading_app/core/di/injection_container.dart';
import 'package:bible_reading_app/core/widgets/reader_pager_bar.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_bloc.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_state.dart';
import 'package:bible_reading_app/features/reader_audio/bloc/reader_audio/reader_audio_event.dart';
import 'package:bible_reading_app/features/reader_audio/enum/reading_content_mode.dart';
import 'package:bible_reading_app/features/reader_audio/widgets/reader_audio_controls.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_bloc.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_event.dart';
import 'package:bible_reading_app/features/story_reader/bloc/story_reader/story_reader_state.dart';
import 'package:bible_reading_app/features/story_reader/widgets/story_page_view.dart';
import 'package:bible_reading_app/features/story_reader/widgets/story_reader_error_view.dart';
import 'package:bible_reading_app/features/story_reader/widgets/story_reader_loading_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class StoryReaderScreen extends StatelessWidget {
  const StoryReaderScreen({
    super.key,
    required this.bookId,
    required this.chapter,
  });

  final String bookId;
  final int chapter;

  void _bindAudioPage(BuildContext context, StoryReaderState state) {
    final story = state.currentStory;
    if (story == null) return;
    context.read<ReaderAudioBloc>().add(
          ReaderAudioPageBound(
            bookId: bookId,
            chapter: chapter,
            mode: ReadingContentMode.story,
            pageId: story.id,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<StoryReaderBloc>()
            ..add(StoryReaderStarted(bookId: bookId, chapter: chapter)),
        ),
        BlocProvider(create: (_) => sl<ReaderAudioBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<StoryReaderBloc, StoryReaderState>(
            listenWhen: (previous, current) =>
                current.status == StoryReaderStatus.loaded &&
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
            title: Text('feature.bookHub.storyModeTitle'.tr()),
          ),
          body: BlocBuilder<StoryReaderBloc, StoryReaderState>(
            builder: (context, state) {
              return switch (state.status) {
                StoryReaderStatus.initial ||
                StoryReaderStatus.loading =>
                  const StoryReaderLoadingView(),
                StoryReaderStatus.error => StoryReaderErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context.read<StoryReaderBloc>().add(
                          StoryReaderStarted(bookId: bookId, chapter: chapter),
                        ),
                  ),
                StoryReaderStatus.loaded when state.currentStory == null =>
                  Center(child: Text('common.error'.tr())),
                StoryReaderStatus.loaded => Column(
                    children: [
                      Expanded(
                        child: StoryPageView(story: state.currentStory!),
                      ),
                      ReaderPagerBar(
                        pageLabel: 'feature.reader.storyProgress'.tr(
                          args: [
                            '${state.currentIndex + 1}',
                            '${state.chapter!.storyUnits.length}',
                          ],
                        ),
                        canGoPrevious: state.canGoPrevious,
                        canGoNext: state.canGoNext,
                        onPrevious: () => context
                            .read<StoryReaderBloc>()
                            .add(const StoryReaderPreviousPage()),
                        onNext: () => context
                            .read<StoryReaderBloc>()
                            .add(const StoryReaderNextPage()),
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
