import 'package:depi_final_project/features/auth/cubit/auth_state.dart';
import 'package:depi_final_project/features/auth/data/services/auth_service.dart';
import 'package:depi_final_project/features/auth/data/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitial());

  final AuthService authService = AuthService();
  final FirestoreService firestoreService = FirestoreService();

  Future register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final credential = await authService.register(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: credential.user!.uid,
        fullName: fullName,
        username: username,
        email: email,
      );

      await firestoreService.createUser(user);
      emit(AuthSuccess());
    } catch (e) {
      String message;
      if (e is FirebaseAuthException) {
        if (e.code == 'email-already-in-use') {
          message = 'This email is already in use.';
        } else if (e.code == 'weak-password') {
          message = 'Password is too weak.';
        } else if (e.code == 'invalid-email') {
          message = 'Please enter a valid email address.';
        } else {
          message = e.message ?? 'Something went wrong. Please try again.';
        }
        emit(AuthError(message));
      } else {
        emit(AuthError('Something went wrong. Please try again.'));
      }
    }
  }

  Future login({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      await authService.login(email: email, password: password);
      emit(AuthSuccess());
    } catch (e) {
      String message;
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found') {
          message = 'No account found with this email.';
        } else if (e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          message = 'Invalid email or password.';
        } else if (e.code == 'invalid-email') {
          message = 'Please enter a valid email address.';
        } else {
          message = e.message ?? 'Something went wrong. Please try again.';
        }
        emit(AuthError(message));
      } else {
        emit(AuthError('Something went wrong. Please try again.'));
      }
    }
  }

  Future<void> resetPassword({required String email}) async {
    emit(AuthLoading());
    try {
      await authService.resetPassword(email: email);
      emit(AuthSuccess());
    } catch (e) {
      String message;
      if (e is FirebaseAuthException) {
        if (e.code == 'invalid-email') {
          message = 'Please enter a valid email address.';
        } else if (e.code == 'user-not-found') {
          message = 'No account found with this email.';
        } else {
          message = e.message ?? 'Something went wrong. Please try again.';
        }
      } else {
        message = 'Something went wrong. Please try again.';
      }
      emit(AuthError(message));
    }
  }

  Future<void> updateProfile({required String username}) async {
    emit(AuthLoading());

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        emit(AuthError('No user is currently logged in.'));
        return;
      }

      final trimmedUsername = username.trim();

      final isAvailable = await firestoreService.isUsernameAvailable(
        username: trimmedUsername,
        currentUid: user.uid,
      );

      if (!isAvailable) {
        emit(AuthError('This username is already taken.'));
        return;
      }

      await firestoreService.updateUserProfile(
        uid: user.uid,
        username: trimmedUsername,
      );

      emit(AuthSuccess());
    } catch (e) {
      emit(AuthError('Failed to update profile. Please try again.'));
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(AuthLoading());

    try {
      await authService.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      emit(AuthSuccess());
    } catch (e) {
      String message;

      if (e is FirebaseAuthException) {
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          message = 'Current password is incorrect.';
        } else if (e.code == 'weak-password') {
          message = 'New password is too weak.';
        } else if (e.code == 'requires-recent-login') {
          message = 'Please log in again before changing your password.';
        } else {
          message = e.message ?? 'Failed to update password.';
        }
      } else {
        message = 'Failed to update password. Please try again.';
      }

      emit(AuthError(message));
    }
  }
}
