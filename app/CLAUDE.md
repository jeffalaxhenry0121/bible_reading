# Bible Reading App — Flutter 프로젝트 구성

> 이 문서는 `app/` 디렉토리(Flutter 코드) 작업에만 적용된다. 성경 md 콘텐츠(`asset/*.md`) 작성 규칙은 저장소 루트의 `CLAUDE.md`를 따른다.

---

## 이 앱의 목적

부모가 아이에게 영어 성경을 동화처럼 읽어주는 앱. `asset/{book}/{book}_{chapter}.md`에 정리된 절(영어 원문 + 동화체 한글 번역 + 단어 표)을 화면에 보여준다. 대상 플랫폼은 iOS · Android(iPadOS 포함, 유니버설).

---

## 프로젝트 철학

1. **아키텍처 명확성** — 레이어 경계를 엄격히 지킨다. Domain 계층은 Flutter 의존성을 갖지 않는다.
2. **화면 ↔ Bloc 1:1 대응** — 화면 하나에 Bloc 하나. 공유 상태는 별도 글로벌 Bloc으로 분리.
3. **UI에 비즈니스 로직 금지** — 화면·위젯은 `BlocBuilder` / `BlocListener`로 상태를 읽고 렌더링만 한다.
4. **1파일 1클래스 (엄수)** — 모든 클래스는 자신만의 파일에 존재한다. private 위젯·데이터 클래스도 예외 없이 별도 파일로 분리한다. 유일한 예외는 `StatefulWidget`과 그 `State` 클래스 쌍 — Flutter 언어 제약상 같은 파일에 둔다.
5. **위젯 단위 분리** — 화면을 작은 위젯으로 쪼개 조립 가능하게 만든다.
6. **UX 완성도** — 로딩·에러·빈 상태(Empty State) 세 가지를 항상 처리한다.
7. **성능 최적화** — `const` 생성자, `RepaintBoundary`, 불필요한 rebuild 방지를 기본으로 한다.
8. **의도가 드러나는 코드** — 변수명·함수명이 충분히 설명적이어야 한다. 주석은 *왜(WHY)*를 설명한다.
9. **아이 눈높이 UX** — 어린 자녀가 직접 탭할 수도 있는 화면이다. 버튼은 크게, 텍스트는 쉽게, 동작은 예측 가능하게 만든다.

---

## 아키텍처: Feature-First + Clean Architecture

```
lib/
├── main.dart
│
├── core/                              # 전체 레이어에서 공유하는 기반 코드
│   ├── constants/                     # 앱 전역 상수 (색상, 문자열, 책 목록 등)
│   ├── errors/                        # Failure 클래스 계층
│   ├── router/                        # GoRouter 라우트 정의
│   ├── theme/                         # ThemeData, 색상·타이포그래피 토큰
│   └── utils/                         # 확장 함수, 헬퍼
│
└── features/                          # 기능 단위 모듈 (feature-first 구조)
    └── [feature_name]/                # 예: chapter_reader, book_list, bookmark
        ├── [feature]_screen.dart      # 화면 진입점 (BlocProvider 생성 + BlocBuilder/BlocListener)
        ├── widgets/                   # 이 화면 전용 위젯 조각들
        │   ├── [feature]_list_item.dart
        │   ├── [feature]_empty_view.dart
        │   ├── [feature]_error_view.dart
        │   └── [feature]_loading_view.dart
        ├── bloc/                      # 상태관리 — Bloc 단위별 하위 폴더 (enum 금지)
        │   └── [bloc_unit]/
        │       ├── [unit]_bloc.dart   # Bloc 클래스 — 이벤트를 받아 상태를 방출
        │       ├── [unit]_event.dart  # 사용자 의도·외부 트리거 정의
        │       └── [unit]_state.dart  # UI가 표현하는 상태 정의 (enum 금지)
        ├── enum/                      # feature 전용 enum (Bloc·UI 상태 등)
        │   ├── [unit]_status.dart     # UI 상태 enum
        │   └── [unit]_result.dart     # (선택) Bloc 전용 일시적 결과 enum
        ├── data/                      # 데이터 레이어
        │   ├── datasource/
        │   │   └── [feature]_local_datasource.dart   # asset md 파싱 등 로컬 소스
        │   ├── model/                 # 파싱 DTO (Entity와 분리)
        │   │   └── [feature]_model.dart
        │   └── repository/
        │       └── [feature]_repository_impl.dart
        └── domain/                    # 도메인 레이어 (Flutter 의존성 ZERO)
            ├── entity/
            │   └── [feature].dart     # 예: Verse, Chapter, VocabEntry
            ├── repository/
            │   └── [feature]_repository.dart
            └── usecase/
                └── get_[feature]s_usecase.dart
```

### 레이어 의존성 방향 (절대 역방향 금지)

```
Screen → Bloc → UseCase → Repository(abstract) ← RepositoryImpl ← DataSource
```

### 이 앱 고유의 데이터 소스

성경 본문은 원격 API가 아니라 `asset/*.md` 파일에서 온다. `data/datasource/`는 `DioClient`가 아니라 **로컬 asset 파서**(md → `Chapter`/`Verse` 엔티티)를 구현한다. 네트워크 레이어(`core/network/`)는 앱에 서버 통신 기능이 생기기 전까지 만들지 않는다 — 없는 레이어를 미리 준비하지 않는다.

---

## 상태 관리: Bloc 패턴

Bloc은 **Event(입력) → Bloc(처리) → State(출력)** 의 단방향 흐름으로 동작한다.

```
사용자 액션
    ↓ add(Event)
  Bloc
    ↓ emit(State)
  BlocBuilder → UI 렌더링
```

### Bloc 폴더 구조 및 타입 배치

**원칙:** `bloc/` 루트에 파일을 직접 두지 않는다. Bloc 하나당 하위 폴더 하나. **enum은 `bloc/` 밖 `enum/` 폴더에 둔다.**

```
bloc/
└── [bloc_unit]/                 # 단위명 = 화면명 또는 역할명 (snake_case)
    ├── [unit]_bloc.dart
    ├── [unit]_event.dart
    └── [unit]_state.dart        # enum 정의 금지

enum/                            # feature 루트 — Bloc과 형제 폴더
├── [unit]_status.dart           # UI 로딩·에러 등 상태 enum
├── [unit]_result.dart           # (선택) Bloc 전용 일시적 결과 enum
└── [unit]_confirm_dialog.dart   # (선택) UI 분기용 enum
```

| 상황 | 폴더·파일 예시 |
|------|----------------|
| 화면 1개 = Bloc 1개 | `bloc/chapter_reader/`, `enum/chapter_reader_status.dart` |
| 화면 1개 + 보조 Bloc (오디오 재생 등) | `bloc/chapter_reader/` + `bloc/chapter_audio/`, `enum/chapter_reader_status.dart` |
| feature에 독립 화면 여러 개 | `bloc/book_list/` + `enum/book_list_status.dart` |

**enum·보조 타입 배치 규칙**

| 타입 | 위치 | 예시 |
|------|------|------|
| UI 상태 enum (`initial`, `loading`, `loaded`, `error`) | `enum/[unit]_status.dart` | `enum/chapter_reader_status.dart` |
| Bloc 상태에만 쓰이는 일시적 결과 enum | `enum/[unit]_result.dart` | `enum/bookmark_toggle_result.dart` |
| UI 분기용 enum (다이얼로그 종류 등) | `enum/[name].dart` | `enum/settings_confirm_dialog.dart` |
| 도메인 개념 (책, 장, 절, 단어 항목 등) | `domain/entity/` 또는 `domain/` | `Book`, `Chapter`, `Verse`, `VocabEntry` |
| extension (enum 보조 메서드) | `domain/entity/[name]_x.dart` | `book_x.dart` |

**금지**
- `bloc/` 안에 enum 파일 배치 (`*_status.dart`, `*_result.dart` 등)
- `*_state.dart` 안에 enum 정의
- `bloc/` 루트에 `*_bloc.dart` 직접 배치
- Bloc 폴더에 Entity·DTO·위젯 클래스 혼재

**`state.dart`와 `enum/` 연결**

```dart
// enum/chapter_reader_status.dart
enum ChapterReaderStatus { initial, loading, loaded, error }

// bloc/chapter_reader/chapter_reader_state.dart
import 'package:equatable/equatable.dart';
import 'package:bible_reading_app/features/chapter_reader/enum/chapter_reader_status.dart';
export 'package:bible_reading_app/features/chapter_reader/enum/chapter_reader_status.dart';
// — UI·테스트에서 state import만으로 status enum 사용 가능

class ChapterReaderState extends Equatable {
  const ChapterReaderState({this.status = ChapterReaderStatus.initial, ...});
  final ChapterReaderStatus status;
  ...
}
```

**테스트 경로** — `lib/` 구조를 그대로 미러링한다.

```
test/features/chapter_reader/bloc/chapter_reader/chapter_reader_bloc_test.dart
```

### Event 파일 패턴

```dart
// [feature]_event.dart
// sealed: 정의된 이벤트 외 다른 타입이 들어올 수 없어 switch가 exhaustive해진다.
sealed class ChapterReaderEvent {
  const ChapterReaderEvent();
}

final class ChapterLoadRequested extends ChapterReaderEvent {
  const ChapterLoadRequested(this.book, this.chapter);
  final String book;
  final int chapter;
}
```

### State 파일 패턴

```dart
// enum/chapter_reader_status.dart
enum ChapterReaderStatus { initial, loading, loaded, error }

// bloc/chapter_reader/chapter_reader_state.dart
import 'package:equatable/equatable.dart';
import 'package:bible_reading_app/features/chapter_reader/enum/chapter_reader_status.dart';
export 'package:bible_reading_app/features/chapter_reader/enum/chapter_reader_status.dart';

class ChapterReaderState extends Equatable {
  const ChapterReaderState({
    this.status = ChapterReaderStatus.initial,
    this.verses = const [],
    this.errorMessage,
  });

  final ChapterReaderStatus status;
  final List<Verse> verses;
  final String? errorMessage;

  // 변경이 필요한 필드만 교체하고 나머지는 유지한다.
  ChapterReaderState copyWith({
    ChapterReaderStatus? status,
    List<Verse>? verses,
    String? errorMessage,
  }) =>
      ChapterReaderState(
        status: status ?? this.status,
        verses: verses ?? this.verses,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, verses, errorMessage];
}
```

### Bloc 파일 패턴

```dart
// [feature]_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

class ChapterReaderBloc extends Bloc<ChapterReaderEvent, ChapterReaderState> {
  ChapterReaderBloc({required GetChapterUseCase getChapterUseCase})
      : _getChapterUseCase = getChapterUseCase,
        super(const ChapterReaderState()) {
    on<ChapterLoadRequested>(_onLoadRequested);
  }

  final GetChapterUseCase _getChapterUseCase;

  Future<void> _onLoadRequested(
    ChapterLoadRequested event,
    Emitter<ChapterReaderState> emit,
  ) async {
    emit(state.copyWith(status: ChapterReaderStatus.loading));

    final result = await _getChapterUseCase((event.book, event.chapter));

    // Either 패턴: Left = 실패, Right = 성공
    result.fold(
      (failure) => emit(state.copyWith(
        status: ChapterReaderStatus.error,
        errorMessage: failure.message,
      )),
      (verses) => emit(state.copyWith(
        status: ChapterReaderStatus.loaded,
        verses: verses,
      )),
    );
  }
}
```

### Screen 파일 패턴

```dart
// [feature]_screen.dart
class ChapterReaderScreen extends StatelessWidget {
  const ChapterReaderScreen({super.key, required this.book, required this.chapter});

  final String book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // GetIt에서 Bloc을 꺼내 초기 이벤트를 즉시 발행한다.
      create: (_) => GetIt.instance<ChapterReaderBloc>()
        ..add(ChapterLoadRequested(book, chapter)),
      child: BlocListener<ChapterReaderBloc, ChapterReaderState>(
        listenWhen: (previous, current) =>
            current.status == ChapterReaderStatus.error &&
            current.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        },
        child: Scaffold(
          body: BlocBuilder<ChapterReaderBloc, ChapterReaderState>(
            builder: (context, state) => switch (state.status) {
              ChapterReaderStatus.initial ||
              ChapterReaderStatus.loading => const ChapterReaderLoadingView(),
              ChapterReaderStatus.error =>
                ChapterReaderErrorView(message: state.errorMessage!),
              ChapterReaderStatus.loaded when state.verses.isEmpty =>
                const ChapterReaderEmptyView(),
              ChapterReaderStatus.loaded =>
                ChapterReaderVerseList(verses: state.verses),
            },
          ),
        ),
      ),
    );
  }
}
```

### BlocBuilder vs BlocListener vs BlocConsumer

| 위젯 | 용도 | 사용 시점 |
|------|------|-----------|
| `BlocBuilder` | 상태 → UI 렌더링 | 상태가 바뀔 때 화면을 다시 그려야 할 때 |
| `BlocListener` | 사이드 이펙트 | 스낵바, 다이얼로그, 라우팅 등 UI를 빌드하지 않을 때 |
| `BlocConsumer` | 둘 다 필요할 때 | Builder + Listener를 하나로 합친 것 |
| `buildWhen` | rebuild 최적화 | 특정 상태 변화에만 rebuild하고 싶을 때 |

```dart
// buildWhen — 불필요한 rebuild를 줄이는 최적화
BlocBuilder<ChapterReaderBloc, ChapterReaderState>(
  buildWhen: (previous, current) => previous.verses != current.verses,
  builder: (context, state) => ChapterReaderVerseList(verses: state.verses),
)
```

---

## 위젯 분리 원칙

### 1파일 1클래스 규칙 (필수)

**모든 클래스는 반드시 독립된 파일에 위치한다.** private(`_` 접두사) 위젯이더라도 파일을 분리한 뒤 public으로 만든다.

```
✅ 올바른 구조
widgets/
├── verse_card.dart          ← VerseCard 클래스만 존재
├── verse_vocab_table.dart   ← VerseVocabTable 클래스만 존재
└── verse_translation.dart   ← VerseTranslation 클래스만 존재

❌ 금지
verse_card.dart              ← VerseCard + _VocabTable + _Translation
```

**유일한 예외 — `StatefulWidget` + `State` 쌍**
Flutter 언어 제약상 `State` 클래스는 반드시 `StatefulWidget`과 같은 파일에 있어야 한다.

```dart
// ✅ 허용: StatefulWidget + State는 하나의 파일
class MyWidget extends StatefulWidget { ... }
class _MyWidgetState extends State<MyWidget> { ... }
```

### 분리 기준

| 기준 | 설명 |
|------|------|
| **1파일 1클래스** | 클래스가 2개 이상이면 무조건 분리 (크기·복잡도 무관) |
| **재사용 가능성** | 다른 feature에서도 쓸 수 있으면 `core/widgets/`로 이동 |
| **복잡도** | 100줄이 넘거나 역할이 둘 이상이면 분리 |
| **상태 독립성** | 독자적인 로컬 상태가 있으면 StatefulWidget으로 분리 |

```dart
/// 절(verse) 하나를 보여주는 카드.
///
/// 탭 시 [onTap] 콜백을 통해 상위(Screen)에서 오디오 재생을 트리거한다.
/// — 위젯 자체는 오디오 로직을 모른다 (관심사 분리).
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.verse,
    required this.onTap,
  });

  final Verse verse;
  final VoidCallback onTap;
}
```

---

## 성능 최적화

### const 위젯 사용
```dart
const Text('고정 텍스트')
const SizedBox(height: 16)
const Divider()
```

### RepaintBoundary
```dart
// 자주 바뀌는 위젯(오디오 재생 인디케이터, 애니메이션)을 고정 UI와 분리할 때 사용.
RepaintBoundary(
  child: AudioProgressIndicator(position: position),
)
```

### 리스트 성능
```dart
// 절이 많은 장(챕터)은 ListView.builder로 lazy rendering 한다.
ListView.builder(
  itemCount: verses.length,
  itemBuilder: (context, index) => VerseCard(verse: verses[index], onTap: () {}),
)
```

### buildWhen으로 Bloc rebuild 최적화
```dart
BlocBuilder<ChapterReaderBloc, ChapterReaderState>(
  buildWhen: (prev, curr) => prev.status != curr.status,
  builder: (context, state) { ... },
)
```

---

## 애니메이션

### 상태 전환 애니메이션
```dart
// 로딩 → 데이터 전환 시 부드러운 전환을 제공한다.
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  child: state.status == ChapterReaderStatus.loading
      ? const ChapterReaderLoadingView(key: ValueKey('loading'))
      : ChapterReaderVerseList(key: ValueKey('list'), verses: state.verses),
)
```

### 페이지 전환 (책 목록 → 장 읽기)
```dart
// Hero tag는 목록과 상세 화면에서 반드시 동일해야 한다.
Hero(tag: 'chapter-cover-$book-$chapter', child: chapterThumbnail)
```

---

## 에러 처리: Either 패턴

```dart
// dartz의 Either<Failure, T> 패턴.
// UseCase가 예외를 throw하지 않아 Bloc에서 try-catch가 불필요하다.
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class AssetParseFailure extends Failure {
  const AssetParseFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
```

### Repository 구현체에서 에러 변환
```dart
@override
Future<Either<Failure, List<Verse>>> getChapter(String book, int chapter) async {
  try {
    final raw = await localDataSource.loadChapterMarkdown(book, chapter);
    return Right(raw.map((m) => m.toEntity()).toList());
  } on FormatException catch (e) {
    return Left(AssetParseFailure('md 파싱 오류: ${e.message}'));
  } catch (e) {
    return Left(AssetParseFailure('알 수 없는 오류: $e'));
  }
}
```

---

## 주석 작성 원칙

"무엇을 하는가"가 아닌 **"왜 이렇게 했는가"** 를 설명한다.

```dart
// registerFactory로 등록해 화면마다 새 Bloc 인스턴스를 생성한다.
// Singleton으로 등록하면 화면 재진입 시 이전 상태가 남아 UX 문제가 생긴다.
sl.registerFactory(() => ChapterReaderBloc(getChapterUseCase: sl()));
```

---

## 테스트 전략

```
test/
└── features/
    └── [feature]/
        ├── domain/usecase/
        │   └── get_chapter_usecase_test.dart
        └── bloc/
            └── [bloc_unit]/
                └── [unit]_bloc_test.dart
```

### UseCase 테스트 (mocktail)

```dart
void main() {
  late GetChapterUseCase useCase;
  late MockChapterRepository mockRepository;

  setUp(() {
    mockRepository = MockChapterRepository();
    useCase = GetChapterUseCase(mockRepository);
  });

  test('성공: Repository 결과를 그대로 반환한다', () async {
    when(() => mockRepository.getChapter('genesis', 1))
        .thenAnswer((_) async => Right(tVerseList));

    final result = await useCase(('genesis', 1));

    expect(result, Right(tVerseList));
    verify(() => mockRepository.getChapter('genesis', 1)).called(1);
  });

  test('실패: AssetParseFailure를 반환한다', () async {
    when(() => mockRepository.getChapter('genesis', 1))
        .thenAnswer((_) async => const Left(AssetParseFailure('broken md')));

    final result = await useCase(('genesis', 1));

    expect(result, const Left(AssetParseFailure('broken md')));
  });
}
```

### Bloc 테스트 (bloc_test)

```dart
import 'package:bloc_test/bloc_test.dart';

void main() {
  late MockGetChapterUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockGetChapterUseCase();
  });

  blocTest<ChapterReaderBloc, ChapterReaderState>(
    'ChapterLoadRequested → [loading, loaded] 순서로 상태 방출',
    setUp: () => when(() => mockUseCase(('genesis', 1)))
        .thenAnswer((_) async => Right(tVerseList)),
    build: () => ChapterReaderBloc(getChapterUseCase: mockUseCase),
    act: (bloc) => bloc.add(const ChapterLoadRequested('genesis', 1)),
    expect: () => [
      const ChapterReaderState(status: ChapterReaderStatus.loading),
      ChapterReaderState(status: ChapterReaderStatus.loaded, verses: tVerseList),
    ],
  );
}
```

---

## 패키지 목록

```yaml
dependencies:
  flutter:
    sdk: flutter

  # 상태관리
  flutter_bloc: ^8.1.6
  bloc: ^8.1.4

  # 라우팅
  go_router: ^15.1.2

  # 함수형 에러 처리
  dartz: ^0.10.1

  # 데이터 모델
  equatable: ^2.0.7

  # 로컬 저장소 (마지막으로 읽은 위치, 즐겨찾기 등)
  shared_preferences: ^2.5.3

  # 다국어 (i18n) — UI 문자열용. 성경 본문 자체는 asset md에서 로드한다.
  easy_localization: ^3.0.7

  # DI
  get_it: ^8.0.3

  # markdown 파싱 (asset/*.md → Verse 엔티티)
  markdown: ^7.2.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  mocktail: ^1.0.4
  bloc_test: ^9.1.7
```

> 원격 API를 붙이기 전까지는 `dio` 등 네트워크 패키지를 추가하지 않는다. 필요해지면 그때 추가한다.

---

## DI 설정 (get_it + Bloc)

```dart
// lib/core/di/injection_container.dart
Future<void> initDependencies() async {
  final sl = GetIt.instance;

  // ── DataSources ──────────────────────────────────────────────────────
  sl.registerLazySingleton<ChapterLocalDataSource>(
    () => ChapterLocalDataSourceImpl(),
  );

  // ── Repositories ─────────────────────────────────────────────────────
  sl.registerLazySingleton<ChapterRepository>(
    () => ChapterRepositoryImpl(localDataSource: sl()),
  );

  // ── UseCases ─────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetChapterUseCase(sl()));

  // ── Blocs ────────────────────────────────────────────────────────────
  // registerFactory: 화면마다 새 인스턴스 생성.
  // Singleton으로 등록하면 화면 재진입 시 이전 상태가 남아 UX 문제가 생긴다.
  sl.registerFactory(
    () => ChapterReaderBloc(getChapterUseCase: sl()),
  );
}
```

---

## 다국어 (i18n) 전략 — UI 문자열

`easy_localization`을 사용한다. **성경 본문(영어 원문·한글 번역·단어 표)은 i18n 대상이 아니다** — `asset/*.md`에서 그대로 로드해서 보여준다. i18n은 앱 UI 문자열(버튼, 설정, 빈 상태 메시지 등)에만 적용한다.

### 파일 구조

```
assets/
└── translations/
    ├── ko.json    # 한국어 (기본 언어 · fallback)
    └── en.json    # English
```

`pubspec.yaml` assets 등록:

```yaml
flutter:
  assets:
    - assets/translations/
    - assets/bible/            # asset/*.md를 app assets로 복사해 번들
```

### 키 이름 규칙 (필수 엄수)

| 분류 | 형식 | 예시 |
|------|------|------|
| 공통 용어 | `common.키영어명` | `common.confirm`, `common.cancel`, `common.retry` |
| 화면별 문자열 | `feature.화면명.키영어명` | `feature.bookList.title`, `feature.chapterReader.nextChapter` |

**세부 규칙**

- 키는 **camelCase** (영어, 소문자 시작)
- 화면명은 feature 폴더명과 일치시킨다: `bookList`, `chapterReader`, `bookmark`, `settings`
- 중첩은 최대 3단계 (`feature.화면명.키`)
- 한 화면에서만 쓰이는 문자열도 반드시 `feature.화면명.*`으로 등록한다. 하드코딩 금지.

### JSON 구조 예시

```json
// ko.json
{
  "common": {
    "confirm": "확인",
    "cancel": "취소",
    "retry": "다시 시도",
    "loading": "불러오는 중...",
    "error": "문제가 생겼어요",
    "back": "뒤로"
  },
  "feature": {
    "bookList": {
      "title": "성경 이야기"
    },
    "chapterReader": {
      "nextChapter": "다음 이야기",
      "prevChapter": "이전 이야기",
      "readAloud": "소리 내어 읽기"
    }
  }
}
```

```json
// en.json
{
  "common": {
    "confirm": "Confirm",
    "cancel": "Cancel",
    "retry": "Retry",
    "loading": "Loading...",
    "error": "Something went wrong",
    "back": "Back"
  },
  "feature": {
    "bookList": {
      "title": "Bible Stories"
    },
    "chapterReader": {
      "nextChapter": "Next Story",
      "prevChapter": "Previous Story",
      "readAloud": "Read Aloud"
    }
  }
}
```

### 코드에서 사용

```dart
Text('common.confirm'.tr())
Text('feature.chapterReader.readAloud'.tr())
```

### main.dart 설정

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ko'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ko'),
      child: const MyApp(),
    ),
  );
}
```

```dart
// MaterialApp에 localizationsDelegates, supportedLocales, locale 연결
MaterialApp(
  localizationsDelegates: context.localizationDelegates,
  supportedLocales: context.supportedLocales,
  locale: context.locale,
  ...
)
```

---

## 성경 콘텐츠 로딩 전략

- **작성**: `asset/md/{book}/{book}_{chapter}.md` (루트 `CLAUDE.md` 규칙)
- **앱 데이터**: `app/assets/bible/{book}/chapter_{n}.json` — 앱·API·다운로드가 **동일 JSON 스키마** 사용 ([`docs/content-format.md`](../../docs/content-format.md))
- **동기화**: `dart run tool/md_to_chapter_json.dart asset/md/genesis/genesis_1.md app/assets/bible/genesis/chapter_1.json`
- **목록**: `app/assets/bible/catalog.json` — 번들된 장 ID·revision·assetPath (미래 REST catalog와 동일 형식)
- `data/datasource/chapter_local_datasource.dart`는 `rootBundle.loadString()` + **`jsonDecode`** 로 Chapter 엔티티 deserialize (md 파서 사용 안 함)
- **미래**: `ContentRepository`가 Bundled / Cached(documents) / Remote(REST) 소스를 revision 비교로 선택
- 새 장 추가: md 작성 → json 변환 → `catalog.json` 갱신 → `pubspec.yaml` assets 확인

---

## 코드 품질 체크리스트

### 구현 완료 전
- [ ] Feature 디렉토리 구조 완성 (screen / widgets / bloc / domain / data)
- [ ] Bloc ↔ Screen 1:1 대응, UI에 비즈니스 로직 없음
- [ ] `bloc/[unit]/` 하위 폴더 구조, enum은 `enum/` 폴더에 분리
- [ ] 로딩·에러·빈 상태·데이터 상태 UI 모두 처리
- [ ] `const` 생성자 적용 (불필요한 리빌드 방지)
- [ ] 핵심 WHY 주석 작성
- [ ] 어린이가 직접 조작해도 안전한 UI인지 확인 (큰 탭 영역, 되돌리기 쉬운 동작)

### 셀프 리뷰 체크
- [ ] Unit Test 최소 2개 (UseCase 성공/실패)
- [ ] Bloc Test 최소 2개 (성공·실패 상태 방출 순서)
- [ ] Magic number·string을 상수로 추출
- [ ] 중복 코드 제거 또는 공통 위젯 분리
- [ ] `flutter analyze` 경고 0건
- [ ] 리스트가 있다면 `ListView.builder` 사용 여부 확인
- [ ] UI 문자열 하드코딩 없이 모두 `.tr()` 사용 (단, 성경 본문 텍스트는 예외)

---

## 커밋 전략

### 기본 원칙

구현 요청을 받으면 **레이어 완성 단위로 커밋**한다. 파일 여러 개를 한 번에 쏟아내지 않고, 논리적으로 완결된 단위마다 멈춰서 커밋한다.

### 커밋 단위 (순서)

| 단계 | 커밋 타이밍 | 예시 |
|------|------------|------|
| 1 | 프로젝트 초기 설정 (패키지, DI, 라우터) | `chore: 프로젝트 초기 설정 및 의존성 추가` |
| 2 | Domain 레이어 완성 (entity + repository 인터페이스 + usecase) | `feat: [기능명] 도메인 레이어 구현` |
| 3 | Data 레이어 완성 (model + datasource + repository impl) | `feat: [기능명] 데이터 레이어 구현` |
| 4 | Bloc 완성 (event + state + status + bloc) | `feat: [기능명] Bloc 상태 관리 구현` |
| 5 | Screen + Widget 완성 | `feat: [기능명] 화면 및 위젯 구현` |
| 6 | 테스트 완성 | `test: [기능명] UseCase·Bloc 단위 테스트 추가` |
| 7 | 버그 수정 또는 리팩터링 | `fix: [수정 내용]` / `refactor: [개선 내용]` |

### 커밋 메시지 형식 (Conventional Commits)

커밋 메시지는 **한글**로 작성한다.

```
<type>: <한 줄 요약 (한글)>

[optional body — 왜 이 구현을 선택했는가를 한글로 설명]
```

| type | 용도 |
|------|------|
| `feat` | 새 기능 |
| `fix` | 버그 수정 |
| `refactor` | 동작 변경 없는 코드 개선 |
| `test` | 테스트 추가·수정 |
| `chore` | 빌드 설정, 패키지, DI 설정 등 |
| `docs` | 문서 |
| `style` | 포매팅, 린트 수정 (로직 변경 없음) |

### Claude의 행동 규칙

- 구현 요청을 완료한 뒤 **반드시 커밋을 제안하거나 직접 커밋**한다 (단, 실제 커밋 실행은 사용자 지시가 있을 때만 — 저장소 루트 지침을 따른다).
- 커밋 전에 `flutter analyze`를 실행해 경고 0건을 확인한다.
- 한 커밋에 여러 레이어를 섞지 않는다 (domain + data를 한 커밋에 묶지 않는다).

---

## Claude에게 요청하는 방법

```
"[레이어] [기능] 구현해줘"

예시:
- "domain 레이어 Verse entity 와 ChapterRepository 인터페이스 만들어줘."
- "data 레이어 ChapterLocalDataSourceImpl 구현해줘. assets/bible/의 md를 파싱해줘."
- "bloc 레이어 ChapterReaderBloc 만들어줘. ChapterLoadRequested 이벤트 처리하고 Either 결과를 상태로 변환해줘."
- "ChapterReaderScreen 만들어줘. BlocProvider로 Bloc 주입하고 BlocBuilder로 state.status switch해서 각 위젯을 보여줘."
- "widgets/verse_card.dart 만들어줘. 탭하면 onTap 콜백은 상위에서 주입받게 해줘."
- "GetChapterUseCase unit test 작성해줘. mocktail로 Repository mock하고 성공·실패 케이스 모두 포함해줘."
```
