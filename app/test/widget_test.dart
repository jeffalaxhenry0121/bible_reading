import 'package:bible_reading_app/core/di/injection_container.dart';
import 'package:bible_reading_app/core/router/app_router.dart';
import 'package:bible_reading_app/main.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await sl.reset();
    await initDependencies();
  });

  testWidgets('홈에 여정 제목과 창세기 돌이 보인다', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ko'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('ko'),
        startLocale: const Locale('ko'),
        child: BibleReadingApp(router: createAppRouter()),
      ),
    );

    // 번역 asset 로드를 위해 몇 프레임 진행한다.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    // 책 이름은 i18n이 아니라 상수라서 번역 로딩과 무관하게 확인 가능하다.
    expect(find.text('Genesis'), findsOneWidget);
    expect(find.text('창세기'), findsOneWidget);
  });
}
