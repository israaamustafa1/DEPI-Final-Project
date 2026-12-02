import 'package:depi_final_project/features/auth/data/services/firestore_srevice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Minimal profile information shown on the Dashboard header.
class DashboardUser {
  final String displayName;
  final String? username;
  final String? email;

  const DashboardUser({required this.displayName, this.username, this.email});

  /// First word of [displayName], used in the greeting.
  String get firstName {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? displayName : parts.first;
  }

  String get initial =>
      displayName.trim().isEmpty ? '?' : displayName.trim()[0].toUpperCase();
}

enum DashboardUserStatus { initial, loading, loaded, unauthenticated }

class DashboardUserState {
  final DashboardUserStatus status;
  final DashboardUser? user;

  const DashboardUserState({
    this.status = DashboardUserStatus.initial,
    this.user,
  });
}

/// Loads the signed-in user's profile with the existing [FirestoreService].
/// If the Firestore profile is missing (for example right after registration,
/// before it has been written) it falls back to FirebaseAuth data.
class DashboardUserCubit extends Cubit<DashboardUserState> {
  DashboardUserCubit({FirestoreService? firestoreService, FirebaseAuth? auth})
    : _firestoreService = firestoreService ?? FirestoreService(),
      _auth = auth ?? FirebaseAuth.instance,
      super(const DashboardUserState());

  final FirestoreService _firestoreService;
  final FirebaseAuth _auth;

  static const int _maxAttempts = 3;

  Future<void> load() async {
    final authUser = _auth.currentUser;
    if (authUser == null) {
      emit(
        const DashboardUserState(status: DashboardUserStatus.unauthenticated),
      );
      return;
    }

    emit(const DashboardUserState(status: DashboardUserStatus.loading));

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        final profile = await _firestoreService.getCurrentUser();
        if (isClosed) return;
        final name = profile.fullName.trim().isNotEmpty
            ? profile.fullName
            : profile.username;
        emit(
          DashboardUserState(
            status: DashboardUserStatus.loaded,
            user: DashboardUser(
              displayName: name,
              username: profile.username,
              email: profile.email,
            ),
          ),
        );
        return;
      } catch (_) {
        if (attempt < _maxAttempts) {
          await Future<void>.delayed(const Duration(seconds: 1));
          if (isClosed) return;
        }
      }
    }

    emit(
      DashboardUserState(
        status: DashboardUserStatus.loaded,
        user: DashboardUser(
          displayName: _fallbackName(authUser),
          email: authUser.email,
        ),
      ),
    );
  }

  String _fallbackName(User user) {
    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final email = user.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Explorer';
  }
}
