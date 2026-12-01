import 'dart:async';

import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_state.dart';
import 'package:depi_final_project/features/gamification/data/models/gamification_models.dart';
import 'package:depi_final_project/features/gamification/data/services/gamification_service.dart';
import 'package:depi_final_project/features/gamification/presentation/gamification_host.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/badge_collection_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/level_rewards_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/statistics_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_gamification_cubit.dart';

String _today() {
  final now = DateTime.now();
  return '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}

final _progress = GamificationProgress(
  totalXp: 700,
  currentStreak: 3,
  bestStreak: 3,
  lastActiveDate: _today(),
  completedQuestCount: 10,
  unlockedBadgeIds: ['first_launch', 'star_explorer', 'spark', 'rising_star'],
  unlockedTitleIds: ['moon_walker', 'space_explorer'],
);

GamificationState get _loaded =>
    GamificationState(status: GamificationStatus.loaded, progress: _progress);

Future<void> _pump(WidgetTester tester, Widget screen, {Size? size}) async {
  tester.view.physicalSize = size ?? const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final cubit = FakeGamificationCubit(_loaded);
  addTearDown(cubit.close);
  await tester.pumpWidget(
    BlocProvider<GamificationCubit>.value(
      value: cubit,
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('Statistics shows real values', (tester) async {
    await _pump(tester, const StatisticsScreen());
    expect(find.text('LV 3'), findsOneWidget);
    expect(find.text('700'), findsOneWidget);
    expect(find.text('3 Days'), findsOneWidget);
    expect(find.text('4 / 8'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Badge Collection shows locked/unlocked and filters', (
    tester,
  ) async {
    await _pump(tester, const BadgeCollectionScreen());
    expect(find.text('First Launch'), findsOneWidget);
    expect(find.text('All (8)'), findsOneWidget);
    expect(find.text('Unlocked (4)'), findsOneWidget);
    expect(find.text('Locked (4)'), findsOneWidget);

    await tester.tap(find.text('Locked (4)'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('First Launch'), findsNothing);
    expect(find.text('Quest Master'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Badge Collection has no overflow on a narrow phone', (
    tester,
  ) async {
    await _pump(
      tester,
      const BadgeCollectionScreen(),
      size: const Size(320 * 3, 640 * 3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Level Rewards lists titles only with lock states', (
    tester,
  ) async {
    await _pump(tester, const LevelRewardsScreen());
    // ListView builds only the visible window. Scroll each required label
    // into view before asserting it, including the last title.
    Future<void> expectVisible(String text, Matcher matcher) async {
      await tester.scrollUntilVisible(
        find.text(text),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(text), matcher);
    }

    await expectVisible('UNLOCKED TITLES', findsOneWidget);
    await expectVisible('UPCOMING TITLES', findsOneWidget);
    await expectVisible('Unlocks at LV 5', findsOneWidget);
    await expectVisible('CURRENT TITLE', findsOneWidget);
    for (final title in GamificationService.titles) {
      final titleFinder = find.byKey(ValueKey('title-${title.name}'));

      await tester.scrollUntilVisible(
        titleFinder,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(titleFinder, findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Level Up dialog appears once per real level-up only', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    final auth = StreamController<User?>();
    final cubit = FakeGamificationCubit(_loaded);
    addTearDown(() async {
      await auth.close();
      await cubit.close();
    });

    await tester.pumpWidget(
      BlocProvider<GamificationCubit>.value(
        value: cubit,
        child: MaterialApp(
          navigatorKey: navKey,
          home: GamificationHost(
            navigatorKey: navKey,
            authStateChanges: auth.stream,
            child: const Scaffold(body: Text('home')),
          ),
        ),
      ),
    );

    // No level change: no dialog.
    final noLevelUp = GamificationService.awardQuestCompletion(
      currentProgress: _progress,
      questId: 'x',
      xpReward: 10,
      completedAt: DateTime(2026, 1, 1),
    );
    expect(noLevelUp.didLevelUp, isFalse);
    cubit.push(_loaded.copyWith(lastUpdate: noLevelUp));
    await tester.pumpAndSettle();
    expect(find.text('LEVEL UP!'), findsNothing);

    // Real level-up: dialog shows.
    final levelUp = GamificationService.awardQuestCompletion(
      currentProgress: const GamificationProgress(totalXp: 190),
      questId: 'y',
      xpReward: 20,
      completedAt: DateTime(2026, 1, 1),
    );
    expect(levelUp.didLevelUp, isTrue);
    cubit.push(_loaded.copyWith(lastUpdate: levelUp));
    await tester.pumpAndSettle();
    expect(find.text('LEVEL UP!'), findsOneWidget);
    expect(find.text('You reached Level 2'), findsOneWidget);
    expect(find.text('Moon Walker'), findsOneWidget);

    // Dismiss.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('LEVEL UP!'), findsNothing);

    // Ordinary state refreshes carrying the same result do not re-open it.
    cubit.push(cubit.state.copyWith(status: GamificationStatus.updating));
    cubit.push(cubit.state.copyWith(status: GamificationStatus.loaded));
    await tester.pumpAndSettle();
    expect(find.text('LEVEL UP!'), findsNothing);
  });
}
