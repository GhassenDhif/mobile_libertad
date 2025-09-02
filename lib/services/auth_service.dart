import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';

/// A simple service class responsible for communicating with the Node.js
/// authentication API. All requests are performed using [Dio].
///
/// For production usage you might want to extract the base URL into a
/// configuration file and handle more error scenarios.
class AuthService {
  /// Base URL of the backend API. Adjust this to point to your server.
  // Update the base URL to point to your local network IP and port.
  // This address should match where your Node.js backend is running.
  static const String baseUrl = 'http://192.168.1.54:4000/api/auth';

  /// Dio instance configured with base options. Additional per‑request
  /// configuration (such as authentication headers) can be added when
  /// constructing new [Dio] instances below.
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  /// Sends a signup request to the API.
  ///
  /// The [data] map should contain keys matching the backend schema: `nom`,
  /// `prenom`, `email`, `numeroTele`, `dateNaissance`, `nomFaculte` and
  /// `password`. If the backend requires a numeric or string date, pass
  /// `dateNaissance` as an ISO8601 string (`YYYY-MM-DD`).
  ///
  /// Returns a map representing the JSON response from the server.
  static Future<Map<String, dynamic>> signUp(Map<String, dynamic> data) async {
    final response = await _dio.post('/signup', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// Sends a login request to the API.
  ///
  /// On success the response contains the user and access token. On
  /// failure an exception will be thrown.
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/login', data: {
      'email': email,
      'password': password,
    });
    return response.data as Map<String, dynamic>;
  }

  /// Fetches the currently authenticated user using the given access token.
  ///
  /// A Bearer token is attached to the request via the `Authorization` header.
  static Future<User> me(String token) async {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: {'Authorization': 'Bearer $token'},
    ));
    final response = await dio.get('/me');
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['user'] ?? data);
  }

  /// Verifies an email using an OTP code.
  static Future<Map<String, dynamic>> verifyOtp(String email, String code) async {
    final response = await _dio.post('/verify-email-otp', data: {
      'email': email,
      'code': code,
    });
    return response.data as Map<String, dynamic>;
  }

  /// Requests a new OTP code to be sent to the given email address.
  static Future<Map<String, dynamic>> resendOtp(String email) async {
    final response = await _dio.post('/resend-email-otp', data: {
      'email': email,
    });
    return response.data as Map<String, dynamic>;
  }

  /// Logs out the current session. Note that the server sets cookies to
  /// invalidate refresh tokens, so there is no return value here.
  static Future<void> logout(String token) async {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: {'Authorization': 'Bearer $token'},
    ));
    await dio.post('/logout');
  }

  /// Updates the profile for the authenticated user.
  ///
  /// This method assumes your backend exposes an endpoint for updating the
  /// current user's profile at `/me` with an HTTP PUT method. Adjust the
  /// endpoint and method as necessary to match your API.
  static Future<User> updateProfile(User updatedUser, String token) async {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: {'Authorization': 'Bearer $token'},
    ));
    final response = await dio.put('/me', data: updatedUser.toJson());
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['user'] ?? data);
  }
}