import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/profile.dart';
import 'package:agros/config/supabase_options.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthStatus { unauthenticated, active }

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class Auth {
  Auth.internal();
  static final Auth instance = Auth.internal();
  factory Auth() => instance;

  GoTrueClient get _auth => Database().client.auth;

  bool get logged => _auth.currentSession != null;
  String? get userUID => _auth.currentUser?.id;

  static String emailForUsername(String username) =>
      '${username.trim().toLowerCase()}@${SupabaseOptions.authEmailDomain}';

  Future<(AuthStatus, Profile?)> resolve() async {
    final uid = userUID;
    if (uid == null) return (AuthStatus.unauthenticated, null);
    try {
      final profile = await Database().fetchProfileFromID(uid);
      if (profile != null) return (AuthStatus.active, profile);
    } catch (e) {
      debugPrint('$e');
    }
    await logout();
    return (AuthStatus.unauthenticated, null);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      await _auth.signInWithPassword(
        email: emailForUsername(username),
        password: password,
      );
    } on AuthException catch (e) {
      debugPrint('$e');
      if (e.code == 'invalid_credentials' || e.statusCode == '400') {
        throw const AuthFailure('Wrong username or password');
      }
      throw const AuthFailure('Could not log in. Please try again.');
    } catch (e) {
      debugPrint('$e');
      throw const AuthFailure('Could not log in. Check your connection.');
    }
  }

  Future<void> register({
    required String username,
    required String password,
    String? firstName,
    String? lastName,
  }) async {
    final name = username.trim();
    try {
      if (!await Database().isUsernameAvailable(name)) {
        throw const AuthFailure('This username is already taken');
      }
      final response = await _auth.signUp(
        email: emailForUsername(name),
        password: password,
        data: {
          'username': name,
          'first_name': firstName?.trim() ?? '',
          'last_name': lastName?.trim() ?? '',
        },
      );
      if (response.session == null) {
        throw const AuthFailure(
          'Account created, but email confirmation is enabled on the server',
        );
      }
    } on AuthFailure {
      rethrow;
    } on AuthException catch (e) {
      debugPrint('$e');
      if (e.code == 'user_already_exists' ||
          e.message.contains('Database error')) {
        throw const AuthFailure('This username is already taken');
      }
      if (e.code == 'weak_password') {
        throw const AuthFailure('Password is too weak');
      }
      throw const AuthFailure(
        'Could not create the account. Please try again.',
      );
    } catch (e) {
      debugPrint('$e');
      throw const AuthFailure(
        'Could not create the account. Check your connection.',
      );
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('$e');
    }
  }
}
