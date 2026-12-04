RAVEX
Turn Your Goals Into Quests.

RAVEX is a gamified productivity mobile application built with Flutter. It transforms everyday tasks into quests, encouraging users to stay productive through XP, levels, streaks, badges, and friendly competitions.
Features
- Authentication: User registration, login, and password reset using Firebase Authentication.
- Quest Management: Create, edit, delete, and track quests with different difficulty levels and XP rewards.
- Focus Timer: Manage focus sessions with start, pause, resume, reset, restart, and add-time options.
- Gamification: Earn XP, progress through levels, maintain streaks, and unlock badges.
- Dashboard: View user progress, daily quests, statistics, and active challenges.
- Friends: Search for users, manage friend requests, and view friend profiles.
- Challenges: Compete with friends in three-day XP-based challenges.
- Notifications: View important activities such as quest completion, XP rewards, achievements, and challenge results.
- Profile: View personal information, XP, level progress, badges, and statistics.
- Statistics: Track completed quests, streaks, XP activity, and productivity progress.
- Settings: Manage profile settings, password, support information, and account access.
  Technologies
- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Cubit (Flutter Bloc)
  Architecture
  The project uses Clean Architecture with Feature-Based Organization.
- Core: Shared configurations, constants, routes, and widgets.
- Features: Application modules organized by functionality.
- Components: Reusable UI components.
- Utils: Shared styling resources, including colors and theme.
  Cubit (Flutter Bloc) is used for state management to separate UI presentation from state-handling logic.
  Project Structure
  lib/
  ├── component/
  ├── core/
  │   ├── config/
  │   ├── constant/
  │   ├── routes/
  │   └── widgets/
  ├── features/
  │   ├── auth/
  │   ├── dashboard/
  │   ├── gamification/
  │   └── profile/
  └── utils/
  Getting Started
  Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Firebase project configuration
  Installation
1. Clone the repository:
   git clone <repository-url>
2. Navigate to the project directory:
   cd RAVEX
3. Install dependencies:
   flutter pub get
4. Configure Firebase for the project.
5. Run the application:
   flutter run
   XP System
   Quest DifficultyXP RewardEasy10 XPMedium20 XPHard30 XP
   Users earn XP by completing quests and progress through levels based on their cumulative XP.
   Challenge System
- Challenges are between two friends.
- Each challenge lasts three days.
- Both players start with zero challenge XP.
- Only XP earned during the challenge period is counted.
- The player with the higher XP wins.
  Team Members
- Nagwa Ahmed
- Sohila Rabie
- Nesma Ashraf
- Israa Mustafa
- Maram Ayman
  RAVEX — Turn Your Goals Into Quests.