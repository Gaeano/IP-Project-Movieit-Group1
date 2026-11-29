import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:movieit/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  late final StreamSubscription<AuthState> _authSubscription;

  Session? _session;
  bool _isLoading = false;
  bool _isPasswordRecovery = false;
  String? _errorMessage;

  AuthProvider({AuthService? authService, bool initialPasswordRecovery = false,})
      : _authService = authService ?? AuthService() {
      _session = _authService.currentSession;
      _isPasswordRecovery = initialPasswordRecovery;
    _authSubscription = _authService.onAuthStateChange.listen((data) {
      _session = data.session;
      if (data.event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
      } else if (data.event == AuthChangeEvent.signedOut) {
        _isPasswordRecovery = false;
      }
      notifyListeners();
    });
  }

  Session? get session => _session;
  User? get user => _session?.user;
  bool get isAuthenticated => _session != null;
  bool get isPasswordRecovery => _isPasswordRecovery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get accessToken => _authService.accessToken;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await _authService.signIn(
        email: email,
        password: password,
      );
      _session = response.session;
      return response.session != null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      // A user record can exist before email confirmation, but without a
      // session Supabase will reject all RLS-protected data operations.
      _session = response.session;
      if (response.session != null) {
        return SignUpResult.authenticated;
      }
      if (response.user?.identities?.isEmpty ?? false){
        _errorMessage = 'An account with this email already exists. Please log in instead.';
        return SignUpResult.failed;
      }

      return SignUpResult.needsEmailConfirmation;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return SignUpResult.failed;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return SignUpResult.failed;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signInWithGoogle();
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Google sign-in failed. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signOut();
      _session = null;
      _isPasswordRecovery = false;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> resendConfirmationEmail(String email) async {
    try{
      await _authService.resendConfirmationEmail(email);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Failed to resend confirmation email. Please try again.';
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _authService.resetPassword(email);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Failed to send reset link. Please try again.';
    }
  }

  Future<bool> updatePassword(String newPassword) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.updatePassword(newPassword);
      _isPasswordRecovery = false;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update password. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String? get avatarUrl {
    final meta = user?.userMetadata;
    final url = (meta?['avatar_url'] ?? meta?['picture']) as String?;
    return (url != null && url.isNotEmpty) ? url : null;
  }

  String get displayName {
    final meta = user?.userMetadata;
    final name = (meta?['full_name'] ?? meta?['name']) as String?;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    final email = user?.email ?? '';
    return email.contains('@') ? email.split('@').first : 'MovieIT User';
  }

  String get userEmail => user?.email ?? '';

  String get initials {
    final parts = displayName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}

enum SignUpResult { authenticated, needsEmailConfirmation, failed }
