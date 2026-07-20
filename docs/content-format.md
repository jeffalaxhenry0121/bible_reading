# 성경 콘텐츠 데이터 형식

앱이 읽는 **단일 진실 공급원(Single Source of Truth)** 은 JSON이다.  
작성·편집은 사람이 읽기 쉬운 `asset/md/` 마크다운으로 하고, 빌드/동기화 시 `app/assets/bible/` JSON으로 변환한다.

## 디렉터리

```
asset/md/                          # 작성용 (부모/편집자)
  genesis/genesis_1.md

app/assets/bible/                  # 앱 번들 / 다운로드 저장 형식
  catalog.json                     # 장 목록·revision (API catalog와 동일 스키마)
  genesis/chapter_1.json           # 장 본문

tool/md_to_chapter_json.dart       # md → json 변환
```

## catalog.json

앱에 **번들된** 장 목록. 나중 REST `GET /v1/catalog` 응답도 이와 같은 형식을 쓴다.

| 필드 | 설명 |
|------|------|
| `schemaVersion` | 스키마 버전 (breaking change 시 증가) |
| `bundledRevision` | 앱에 포함된 catalog 전체 revision |
| `chapters[].id` | `genesis_1` 형식 고유 ID |
| `chapters[].revision` | 장 단위 revision (API/다운로드 diff용) |
| `chapters[].assetPath` | 번들 asset 경로 |

## chapter JSON (예: genesis/chapter_1.json)

```json
{
  "schemaVersion": 2,
  "id": "genesis_1",
  "bookId": "genesis",
  "chapter": 1,
  "revision": 2,
  "title": { "en": "Genesis 1", "ko": "창세기 1장" },
  "summaryKo": "장 요약 (동화체)",
  "closingKo": "장 마무리 문장",
  "verses": [
    {
      "number": 1,
      "english": "In the beginning...",
      "translationKo": "아주 먼 옛날...",
      "vocabulary": [
        { "english": "God", "meaningKo": "하나님" }
      ]
    }
  ],
  "storyUnits": [
    {
      "id": "before_light",
      "order": 0,
      "titleKo": "아무것도 없을 때",
      "titleEn": "Before the light",
      "summaryKo": "짧은 설명 (카드·페이지 상단)",
      "narrativeKo": "이어 읽기용 동화체 본문",
      "narrativeEn": "Optional English paragraph",
      "verseRange": { "start": 1, "end": 2 },
      "vocabulary": []
    }
  ]
}
```

- **절별 읽기**: `verses[]` — 한 페이지 = 한 절, prev/next로 이동
- **스토리 읽기**: `storyUnits[]` — 한 페이지 = 한 스토리 (제목·summaryKo·narrativeKo), prev/next로 이동
- `vocabulary` in storyUnits: 해당 verseRange 절들의 단어 dedupe

## md 스토리 섹션 (작성용)

`asset/md/...md` 하단 `# 스토리 단위` 섹션에서 narrative를 작성하고 변환기가 JSON `storyUnits`로 만든다.

```markdown
## 스토리: 아무것도 없을 때
<!-- id: before_light -->
<!-- order: 0 -->
<!-- verses: 1-2 -->
<!-- titleEn: Before the light -->

> 옛날, 세상이 텅 비어 있던 아주 먼 옛날의 이야기예요.

**Optional English summary paragraph.**

이어 읽기용 한글 본문...
```

## md → json 변환

```bash
dart run tool/md_to_chapter_json.dart \
  asset/md/genesis/genesis_1.md \
  app/assets/bible/genesis/chapter_1.json
```

## 나중 API / 다운로드 설계 (미구현)

동일 JSON을 그대로 쓰면 앱 코드 변경을 최소화할 수 있다.

```
ContentRepository (abstract)
  ├── BundledContentSource     # rootBundle + catalog.json
  ├── CachedContentSource      # documents/bible/ (다운로드본)
  └── RemoteContentSource      # REST (미래)

흐름:
1. catalog 로드 (번들 또는 API)
2. revision 비교 → 필요 시 GET /v1/chapters/{id} 다운로드
3. JSON을 로컬 캐시에 저장 후 Chapter 엔티티로 deserialize
```

REST 예시 (미래):

- `GET /v1/catalog` → `catalog.json`과 동일
- `GET /v1/chapters/genesis_1` → `chapter_1.json`과 동일
- `revision` 또는 `ETag`로 업데이트 판단

앱 DataSource는 **md 파서가 아니라 `dart:convert` JSON deserialize** 를 사용한다.

## 로컬 녹음 (서버 전송 없음)

부모 목소리 녹음은 **기기 `documents/recordings/` 에만** 저장한다.

```
documents/recordings/
  manifest.json
  genesis_1_verse_3_ko.m4a
  genesis_1_story_day_1_en.m4a
```

클립 ID: `{bookId}_{chapter}_{mode}_{pageId}_{locale}`

- 절별: `pageId` = 절 번호 (`"3"`)
- 스토리: `pageId` = story unit id (`"day_1"`)
- `locale`: `ko` | `en`

본문 JSON과 분리. API 동기화는 하지 않는다.
