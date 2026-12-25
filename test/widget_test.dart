import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/app/app_shell.dart';
import 'package:flutter_starter/features/home/presentation/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows splash and enters the app shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GachaDemoApp());

    expect(find.text('星穹抽卡'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('探索'), findsOneWidget);
    expect(find.text('抽卡'), findsOneWidget);

    await tester.tap(find.text('抽卡'));
    await tester.pump();
    expect(find.text('抽卡中心'), findsOneWidget);

    await tester.tap(find.text('收藏'));
    await tester.pump();
    expect(find.text('星辉图鉴'), findsOneWidget);

    await tester.tap(find.text('我的'));
    await tester.pump();
    expect(find.text('我的航线'), findsOneWidget);
  });

  testWidgets('keeps the collection filter when switching tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    await tester.tap(find.byKey(const Key('tab-collection')));
    await tester.pumpAndSettle();
    expect(find.text('月面信使'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rarity-filter-SSR')));
    await tester.pumpAndSettle();
    expect(find.text('极光观测者'), findsOneWidget);
    expect(find.text('月面信使'), findsNothing);

    await tester.tap(find.byKey(const Key('tab-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page-collection')), findsNothing);
    await tester.tap(find.byKey(const Key('tab-collection')));
    await tester.pumpAndSettle();

    expect(find.text('极光观测者'), findsOneWidget);
    expect(find.text('月面信使'), findsNothing);
  });

  testWidgets('switches immediately when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const AppShell(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(HomePage), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-profile')));
    await tester.pump();
    expect(find.text('我的航线'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });
}
