import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:living_calendar/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> launchAndBoot(WidgetTester tester) async {
    app.main();
    await tester.pump(const Duration(seconds: 4));
  }

  Future<void> switchMode(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip(label));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('모바일: 시계 모드로 부팅하고 세 모드 전환이 모두 렌더링된다', (
    tester,
  ) async {
    await launchAndBoot(tester);

    expect(find.byTooltip('Ambient Clock'), findsOneWidget);
    expect(find.byTooltip('Calendar Frame'), findsOneWidget);
    expect(find.byTooltip('Memory Timeline'), findsOneWidget);
    expect(find.text('오늘의 일정'), findsOneWidget);

    await switchMode(tester, 'Calendar Frame');
    expect(find.byTooltip('이전 달'), findsOneWidget);
    expect(find.byTooltip('다음 달'), findsOneWidget);
    expect(find.text('일'), findsWidgets);
    expect(find.text('추석'), findsOneWidget);

    await switchMode(tester, 'Memory Timeline');
    expect(find.text('오늘의 흐름'), findsOneWidget);
    expect(find.text('아침'), findsOneWidget);
    expect(find.text('밤'), findsOneWidget);

    await switchMode(tester, 'Ambient Clock');
    expect(find.text('오늘의 일정'), findsOneWidget);
  });

  testWidgets('설정 시트에 그날의 추억 토글이 표시된다', (tester) async {
    await launchAndBoot(tester);

    final Finder settingsButton = find.byTooltip('표시 설정');
    if (settingsButton.evaluate().isEmpty) {
      await tester.tap(find.byTooltip('Show menu'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('표시 설정'));
    } else {
      await tester.tap(settingsButton);
    }
    await tester.pump(const Duration(seconds: 1));
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }

    expect(find.text('표시 및 재생 설정'), findsOneWidget);
    expect(find.text('그날의 추억 배경'), findsOneWidget);
    expect(find.text('지난 3년간 오늘과 같은 날에 찍은 사진을 배경에 먼저 보여줍니다.'), findsOneWidget);
  });
}
