import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Notifies GoRouter to re-run its redirect whenever the FirebaseAuth user
/// changes (sign-in, sign-out, session restored on startup).
///
/// The notification is debounced slightly so that the screen which triggered
/// the sign-in (Login) can finish its own success handling (snackbar,
/// "Remember me" persistence) before the router moves to the Dashboard.
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(
    Stream<User?> stream, {
    Duration delay = const Duration(milliseconds: 350),
  }) : _delay = delay {
    _subscription = stream.listen((_) {
      _timer?.cancel();
      _timer = Timer(_delay, notifyListeners);
    });
  }

  final Duration _delay;
  late final StreamSubscription<User?> _subscription;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _subscription.cancel();
    super.dispose();
  }
}
