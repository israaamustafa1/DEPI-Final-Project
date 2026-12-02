import 'package:depi_final_project/core/widgets/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Shell that hosts the five main tabs and the single shared
/// [AppBottomNavigation]. Used as the builder of the app's
/// `StatefulShellRoute` in `Routes.routes`.
///
/// Feature screens must NOT add their own bottom navigation; they are simply
/// registered inside the matching branch in routes.dart.
class MainShellScaffold extends StatelessWidget {
  const MainShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// The Navigator that holds the currently selected branch's own stack
  /// (e.g. Friends -> Friend Profile).
  NavigatorState? get _branchNavigator => navigationShell
      .route
      .branches[navigationShell.currentIndex]
      .navigatorKey
      .currentState;

  void _onTap(int index) {
    // goBranch switches branch without pushing duplicate pages and restores
    // that branch's own stack. Tapping the active tab again returns it to its
    // root screen.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  /// System back, in priority order:
  ///  1. a nested screen inside the current branch is popped first;
  ///  2. at the root of a non-Home branch, go to Home;
  ///  3. at the Home root, leave the app.
  ///
  /// GoRouter's own `popRoute` already offers the back event to the deepest
  /// branch Navigator before the root Navigator reaches this handler; step 1
  /// is kept here as an explicit guard so the result does not depend on that
  /// ordering.
  Future<void> _onSystemBack() async {
    final branchNavigator = _branchNavigator;
    // maybePop (not pop) so a PopScope / route inside the branch can veto it.
    if (branchNavigator != null && branchNavigator.canPop()) {
      await branchNavigator.maybePop();
      return;
    }
    if (navigationShell.currentIndex != 0) {
      navigationShell.goBranch(0);
      return;
    }
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Always intercepted. Whether a back press pops a nested screen, returns
      // to Home or exits is decided in [_onSystemBack] from the live branch
      // Navigator state, not from a value captured at build time.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onSystemBack();
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNavigation(
          currentIndex: navigationShell.currentIndex,
          onTap: _onTap,
        ),
      ),
    );
  }
}
