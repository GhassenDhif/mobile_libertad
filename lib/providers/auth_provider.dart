import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import 'dart:convert';

/// Provider that exposes the authentication state and actions to the UI.
///
/// [AuthNotifier] holds the current user and access token. It persists the
/// token to [SharedPreferences] so the user remains logged in between app
/// restarts. Methods on this class proxy to [AuthService] for network
/// operations. Errors thrown by network calls will surface to the caller
/// for handling in the UI.
class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  AuthNotifier(this._ref) : super(const AsyncValue.loading()) {
    _loadFromPrefs();
  }

  final Ref _ref;
  String? _token;

  /// Loads the access token and user data from shared preferences. If a token
  /// exists, fetches the current user from the backend and sets the state
  /// accordingly. Otherwise sets the state to `null`.
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString('accessToken');
    if (storedToken != null) {
      try {
        final user = await AuthService.me(storedToken);
        _token = storedToken;
        // Attempt to merge local profile fields stored in preferences
        final profileStr = prefs.getString('user_profile');
        if (profileStr != null) {
          try {
            final localJson = json.decode(profileStr) as Map<String, dynamic>;
            final localProfile = User.fromJson(localJson);
            final combinedUser = User(
              id: user.id,
              nom: user.nom,
              prenom: user.prenom,
              email: user.email,
              numeroTele: user.numeroTele,
              dateNaissance: user.dateNaissance,
              nomFaculte: user.nomFaculte,
              avatarUrl: user.avatarUrl,
              verified: user.verified,
              about: localProfile.about.isNotEmpty ? localProfile.about : user.about,
              hashtags: localProfile.hashtags.isNotEmpty ? localProfile.hashtags : user.hashtags,
              languages: localProfile.languages.isNotEmpty ? localProfile.languages : user.languages,
              photos: localProfile.photos.isNotEmpty ? localProfile.photos : user.photos,
            );
            state = AsyncValue.data(combinedUser);
          } catch (_) {
            // If parsing fails, fallback to remote user
            state = AsyncValue.data(user);
          }
        } else {
          state = AsyncValue.data(user);
        }
      } catch (e, st) {
        debugPrint('Failed to load user: $e');
        state = AsyncValue.data(null);
      }
    } else {
      state = const AsyncValue.data(null);
    }
  }

  /// Returns the current access token if available. Use this when making
  /// authenticated API requests outside of [AuthService].
  String? get token => _token;

  /// Initiates a sign up request. Returns the raw JSON response from the
  /// backend so the caller can inspect fields such as `needsVerification`.
  Future<Map<String, dynamic>> signUp({
    required String nom,
    required String prenom,
    required String email,
    required String numeroTele,
    required DateTime dateNaissance,
    required String nomFaculte,
    required String password,
  }) async {
    final payload = {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'numeroTele': numeroTele,
      'dateNaissance': dateNaissance.toIso8601String(),
      'nomFaculte': nomFaculte,
      'password': password,
    };
    final res = await AuthService.signUp(payload);
    // If the server immediately signs the user in, store the token.
    if (res.containsKey('accessToken')) {
      final token = res['accessToken'] as String?;
      final userJson = res['user'] as Map<String, dynamic>?;
      if (token != null && userJson != null) {
        final user = User.fromJson(userJson);
        await _storeTokenAndUser(token, user);
      }
    }
    return res;
  }

  /// Logs a user in with the given credentials. On success the access
  /// token and user are stored and the state is updated. Errors are
  /// propagated to the caller to handle.
  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final res = await AuthService.login(email, password);
      final token = res['accessToken'] as String?;
      final userJson = res['user'] as Map<String, dynamic>?;
      if (token != null && userJson != null) {
        final user = User.fromJson(userJson);
        await _storeTokenAndUser(token, user);
      } else {
        throw Exception('Missing token or user in response');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Saves the access token and user locally and updates the state.
  Future<void> _storeTokenAndUser(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', token);
    _token = token;
    state = AsyncValue.data(user);
  }

  /// Verifies the email using the given code. On success the backend
  /// returns a fresh token and user; those values are stored just like
  /// in [login].
  Future<void> verifyOtp(String email, String code) async {
    final res = await AuthService.verifyOtp(email, code);
    final token = res['accessToken'] as String?;
    final userJson = res['user'] as Map<String, dynamic>?;
    if (token != null && userJson != null) {
      final user = User.fromJson(userJson);
      await _storeTokenAndUser(token, user);
    }
  }

  /// Requests a new OTP code to be sent to the given email address.
  Future<void> resendOtp(String email) async {
    await AuthService.resendOtp(email);
  }

  /// Updates the current user's profile. This triggers a network request to
  /// the backend and updates the state with the returned user object.
  Future<void> updateProfile(User updatedUser) async {
    // Persist the updated user profile locally and update state without
    // sending a network request. The backend does not support updating
    // arbitrary profile fields, so we store the profile in shared prefs.
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_profile', json.encode(updatedUser.toJson()));
      state = AsyncValue.data(updatedUser);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// Logs the current user out. Clears the stored token and resets state.
  Future<void> logout() async {
    final currentToken = _token;
    if (currentToken != null) {
      try {
        await AuthService.logout(currentToken);
      } catch (e) {
        // ignore logout errors – we clear local state regardless
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    _token = null;
    state = const AsyncValue.data(null);
  }
}

/// Riverpod provider that exposes the [AuthNotifier].
final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref);
});