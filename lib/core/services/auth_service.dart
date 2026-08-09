import 'package:flutter/foundation.dart';

/// A signed-in KrishiNetra user. Populated by whichever auth method
/// succeeded — phone OTP, Google, or offline guest mode.
@immutable
final class AuthUser {
  const AuthUser({
    required this.uid,
    this.phoneNumber,
    this.displayName,
    this.email,
    this.photoUrl,
    this.isGuest = false,
  });

  final String uid;
  final String? phoneNumber;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final bool isGuest;

  String get greetingName {
    if (isGuest) return 'Guest Farmer';
    return displayName ?? phoneNumber ?? 'Farmer';
  }
}

sealed class AuthState {
  const AuthState();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthPhoneOtpSent extends AuthState {
  const AuthPhoneOtpSent(this.phoneNumber);
  final String phoneNumber;
}

final class AuthAuthenticating extends AuthState {
  const AuthAuthenticating();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AuthUser user;
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message);
  final String message;
}

/// Thin abstraction over authentication so screens never talk to a specific
/// backend directly. Backed today by a realistic in-memory simulation;
/// swapping the method bodies for real `firebase_auth` / `google_sign_in`
/// calls is a self-contained change once Firebase is provisioned.
final class AuthService {
  AuthUser? _cachedUser;

  AuthUser? get cachedUser => _cachedUser;

  bool get isAuthenticated => _cachedUser != null;

  Future<AuthState> signInWithPhone(String phoneNumber) async {
    try {
      await Future.delayed(const Duration(milliseconds: 900));
      return AuthPhoneOtpSent(phoneNumber);
    } catch (_) {
      return const AuthFailure(
        'Could not send OTP right now. Check your connection or continue as guest.',
      );
    }
  }

  Future<AuthState> verifyOTP({
    required String phoneNumber,
    required String smsCode,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 900));

      if (smsCode.length != 6) {
        return const AuthFailure('Enter the complete 6-digit code.');
      }

      final AuthUser user = AuthUser(
        uid: 'phone_${phoneNumber.hashCode}',
        phoneNumber: phoneNumber,
      );
      _cachedUser = user;
      return AuthAuthenticated(user);
    } catch (_) {
      return const AuthFailure('Verification failed. Please try again.');
    }
  }

  Future<AuthState> signInWithGoogle() async {
    try {
      await Future.delayed(const Duration(milliseconds: 900));

      final AuthUser user = const AuthUser(
        uid: 'google_demo_user',
        displayName: 'Farmer Account',
        email: 'farmer@example.com',
      );
      _cachedUser = user;
      return AuthAuthenticated(user);
    } catch (_) {
      return const AuthFailure(
        'Google sign-in is unavailable right now. Try phone login or continue as guest.',
      );
    }
  }

  AuthState continueAsGuest() {
    final AuthUser guest = AuthUser(
      uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      isGuest: true,
    );
    _cachedUser = guest;
    return AuthAuthenticated(guest);
  }

  Future<void> signOut() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
    } finally {
      _cachedUser = null;
    }
  }
}

/// App-wide singleton — every screen shares this one instance.
final AuthService authService = AuthService();
