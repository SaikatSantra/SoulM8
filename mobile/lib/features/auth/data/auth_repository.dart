import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await ApiClient.client.post(
        ApiConstants.login,
        data: {
          'identifier': identifier.trim(),
          'password': password,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      // Only save session if backend didn't require Email OTP verification
      if (data['requiresVerification'] != true &&
          data['token'] != null &&
          data['user'] != null) {
        final token = data['token'] as String;
        final user = Map<String, dynamic>.from(data['user'] as Map);
        await SecureStorageService.saveToken(token);
        await SecureStorageService.saveUserRaw(jsonEncode(user));
      }

      return data;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ??
          'Login failed. Please check your credentials.';
      throw Exception(errorMsg);
    }
  }

  Future<Map<String, dynamic>> register({
    String? email,
    String? phoneNumber,
    required String password,
    required String displayName,
    String? bio,
    String? companionName,
    String? companionGender,
  }) async {
    try {
      final response = await ApiClient.client.post(
        ApiConstants.register,
        data: {
          if (email != null && email.isNotEmpty) 'email': email.trim(),
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phoneNumber': phoneNumber.trim(),
          'password': password,
          'displayName': displayName.trim(),
          if (bio != null) 'bio': bio.trim(),
          'companionName': companionName ?? 'Mira',
          'companionGender': companionGender ?? 'female',
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (data['requiresVerification'] != true &&
          data['token'] != null &&
          data['user'] != null) {
        final token = data['token'] as String;
        final user = Map<String, dynamic>.from(data['user'] as Map);
        await SecureStorageService.saveToken(token);
        await SecureStorageService.saveUserRaw(jsonEncode(user));
      }

      return data;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ??
          'Registration failed. Please try again.';
      throw Exception(errorMsg);
    }
  }

  /// Signs in via Google Account picker and exchanges Google token for Soulm8 JWT.
  /// Returns null if the user cancels the Google picker dialog.
  Future<Map<String, dynamic>?> signInWithGoogle({
    String? companionName,
    String? companionGender,
  }) async {
    GoogleSignInAccount? account;
    try {
      final googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
        clientId: kIsWeb && ApiConstants.googleClientId.isNotEmpty
            ? ApiConstants.googleClientId
            : null,
        serverClientId: !kIsWeb && ApiConstants.googleClientId.isNotEmpty
            ? ApiConstants.googleClientId
            : null,
      );

      account = await googleSignIn.signIn();
    } catch (err) {
      final msg = err.toString();
      if (msg.contains('ClientID') || msg.contains('google-signin-client_id')) {
        throw Exception(
          'Google Sign-In is not configured yet. Add your Google Web Client ID to GOOGLE_CLIENT_ID or mobile/web/index.html.',
        );
      }
      if (msg.contains('ApiException: 10')) {
        throw Exception(
          'Google Sign-In OAuth mismatch (code 10). Confirm this build\'s SHA-1 fingerprint and com.soulm8.soulm8_app are registered in Google Cloud Console and your Gmail is added as a Test User.',
        );
      }
      throw Exception('Google Sign-In unavailable on this device/browser: $msg');
    }

    if (account == null) {
      return null; // User cancelled picker
    }

    final googleAuth = await account.authentication;
    if ((googleAuth.idToken == null || googleAuth.idToken!.isEmpty) &&
        (googleAuth.accessToken == null || googleAuth.accessToken!.isEmpty)) {
      throw Exception(
        'Google Sign-In did not return a valid token. Check your OAuth Client ID configuration.',
      );
    }

    try {
      final response = await ApiClient.client.post(
        ApiConstants.googleAuth,
        data: {
          if (googleAuth.idToken != null) 'idToken': googleAuth.idToken,
          if (googleAuth.accessToken != null)
            'accessToken': googleAuth.accessToken,
          if (companionName != null && companionName.isNotEmpty)
            'companionName': companionName.trim(),
          if (companionGender != null && companionGender.isNotEmpty)
            'companionGender': companionGender,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final token = data['token'] as String;
      final user = Map<String, dynamic>.from(data['user'] as Map);

      await SecureStorageService.saveToken(token);
      await SecureStorageService.saveUserRaw(jsonEncode(user));

      return data;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ??
          'Google Sign-In failed on server. Please try again.';
      throw Exception(errorMsg);
    }
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await ApiClient.client.post(
        ApiConstants.verifyOtp,
        data: {
          'email': email.trim().toLowerCase(),
          'otp': otp.trim(),
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final token = data['token'] as String;
      final user = Map<String, dynamic>.from(data['user'] as Map);

      await SecureStorageService.saveToken(token);
      await SecureStorageService.saveUserRaw(jsonEncode(user));

      return data;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ??
          'Verification failed. Please check your code.';
      throw Exception(errorMsg);
    }
  }

  Future<Map<String, dynamic>> resendOtp({required String email}) async {
    try {
      final response = await ApiClient.client.post(
        ApiConstants.resendOtp,
        data: {'email': email.trim().toLowerCase()},
      );
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ??
          'Could not resend verification code.';
      throw Exception(errorMsg);
    }
  }

  Future<Map<String, dynamic>?> getMe() async {
    try {
      final response = await ApiClient.client.get(ApiConstants.me);
      final user = Map<String, dynamic>.from(response.data as Map);
      await SecureStorageService.saveUserRaw(jsonEncode(user));
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? phoneNumber,
  }) async {
    try {
      final response = await ApiClient.client.put(
        '/auth/profile',
        data: {
          if (displayName != null) 'displayName': displayName.trim(),
          if (bio != null) 'bio': bio.trim(),
          if (avatarUrl != null) 'avatarUrl': avatarUrl.trim(),
          if (phoneNumber != null) 'phoneNumber': phoneNumber.trim(),
        },
      );

      final updatedUser = Map<String, dynamic>.from(response.data as Map);
      await SecureStorageService.saveUserRaw(jsonEncode(updatedUser));
      return updatedUser;
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['error'] ?? 'Could not update profile.';
      throw Exception(errorMsg);
    }
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await SecureStorageService.clearAll();
  }
}
