# RAVEX Gamification module

This module currently implements the agreed MVP Gamification rules.

## Files
- `data/models/gamification_models.dart`: progress, level, badge and title data.
- `data/services/gamification_service.dart`: pure calculations (no Firebase/UI).
- `data/services/gamification_firestore_service.dart`: Firestore read/write and transaction-based duplicate protection.
- `cubit/gamification_state.dart`: UI state.
- `cubit/gamification_cubit.dart`: loads progress and processes completed quests for the UI.

## Agreed MVP rules
- Quest XP is supplied by Quest Management: Easy 10, Medium 20, Hard 30. Gamification consumes the Quest's `xpReward`; it does not recalculate it.
- Levels use the cumulative thresholds in `GamificationService.levels`.
- A user increases their streak once per local calendar day. Additional quests on the same day do not increase it.
- A missed calendar day resets the active streak on the next completed quest. Best streak is retained.
- Active badges: Quest, Streak and Level.
- Challenge and Social/Friends badges are deferred until those modules provide their final data contracts.
- Level titles: Moon Walker (2), Space Explorer (3), Cosmic Voyager (5), Nebula Guardian (8), Galactic Legend (10).

## Firestore structure

The module stores data below the existing user document:

```text
users/{userId}/gamification/progress
users/{userId}/gamification/processed_quests/items/{questId}
```

The progress document stores totals and unlocked IDs. Each processed Quest gets its own marker document. Both writes happen in one Firestore transaction, preventing two devices from awarding the same Quest twice.

`lastActiveDate` is stored as a local calendar date string (`yyyy-MM-dd`). `completedAt` must therefore be passed as the user's local `DateTime` by the caller. Time-zone travel/DST policy beyond local-device calendar dates is not implemented in this MVP.

## Contract from Quest Management

Call `GamificationCubit.completeQuest` only after Quest Management has successfully completed the Quest:

- `userId`: authenticated Firebase user UID.
- `questId`: stable Firestore-safe Quest document ID.
- `xpReward`: XP already assigned to that Quest (10/20/30 per the agreed difficulty mapping).
- `completedAt`: completion time in the user's local time.
- `isCompleted`: must be `true`.

The Firestore transaction prevents duplicate rewards but does not itself update or verify the Quest document. Quest Management remains responsible for marking the Quest completed.

## Basic usage

Provide the Cubit at the screen/module boundary, then load the signed-in user's progress:

```dart
final cubit = context.read<GamificationCubit>();
await cubit.loadProgress(firebaseAuth.currentUser!.uid);
```

Quest completion is coordinated by `QuestCubit` and `GamificationCubit`. The
Gamification Firestore transaction reads the Quest's stored `xp` value, marks
the Quest completed, and updates progress + the duplicate guard atomically:

```dart
final result = await context.read<GamificationCubit>().completeQuest(
  userId: currentUser.uid,
  questId: quest.id,
);
```

Read `state.progress` for current totals and `state.lastUpdate` for newly unlocked badges/titles and level-up information. Do not calculate gamification rules in widgets.

## Integration notes
- `QuestModel.xp` is the reward set by Quest Management. Gamification must use
  that stored value and must not recalculate it from difficulty.
- `GamificationService` owns XP totals, level thresholds, streaks, badges and
  titles. `users/{uid}.xp` and `users/{uid}.level` are compatibility mirrors.
- The completion transaction writes Quest status, Gamification progress,
  processed-quest idempotency record and user compatibility fields together.
- Confirm Firestore security rules permit the authenticated user to access only
  their own Quest and Gamification records. Rules were not included in this
  source archive and were not changed.
