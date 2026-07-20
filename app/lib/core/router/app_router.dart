import 'package:bible_reading_app/features/book_hub/book_hub_screen.dart';
import 'package:bible_reading_app/features/book_journey/book_journey_screen.dart';
import 'package:bible_reading_app/features/story_reader/story_reader_screen.dart';
import 'package:bible_reading_app/features/verse_reader/verse_reader_screen.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const BookJourneyScreen(),
      ),
      GoRoute(
        path: '/books/:bookId',
        builder: (context, state) {
          final bookId = state.pathParameters['bookId']!;
          return BookHubScreen(bookId: bookId);
        },
        routes: [
          GoRoute(
            path: 'verse',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final chapter =
                  int.tryParse(state.uri.queryParameters['chapter'] ?? '1') ??
                      1;
              return VerseReaderScreen(bookId: bookId, chapter: chapter);
            },
          ),
          GoRoute(
            path: 'story',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final chapter =
                  int.tryParse(state.uri.queryParameters['chapter'] ?? '1') ??
                      1;
              return StoryReaderScreen(bookId: bookId, chapter: chapter);
            },
          ),
        ],
      ),
    ],
  );
}
