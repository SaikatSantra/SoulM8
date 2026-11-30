import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/storage/local_database.dart';
import '../../../core/network/socket_client.dart';
import '../../friends/presentation/friends_controller.dart';
import '../../ai_companion/presentation/ai_chat_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

enum AuthActionResult { authenticated, requiresVerification, cancelled, failed }

class AuthState {
  final bool isInitializing;
  final bool isLoading;
  final bool isGoogleLoading;
  final bool isAuthenticated;
  final Map<String, dynamic>? user;
  final String? errorMessage;
  final String? pendingVerificationEmail;
  final String? pendingMaskedEmail;
  final String? pendingPurpose;

  AuthState({
    this.isInitializing = false,
    this.isLoading = false,
    this.isGoogleLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.errorMessage,
    this.pendingVerificationEmail,
    this.pendingMaskedEmail,
    this.pendingPurpose,
  });

  AuthState copyWith({
    bool? isInitializing,
    bool? isLoading,
    bool? isGoogleLoading,
    bool? isAuthenticated,
    Map<String, dynamic>? user,
    String? errorMessage,
    String? pendingVerificationEmail,
    String? pendingMaskedEmail,
    String? pendingPurpose,
    bool clearPending = false,
  }) {
    return AuthState(
      isInitializing: isInitializing ?? this.isInitializing,
      isLoading: isLoading ?? this.isLoading,
      isGoogleLoading: isGoogleLoading ?? this.isGoogleLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      errorMessage: errorMessage,
      pendingVerificationEmail: clearPending
          ? null
          : (pendingVerificationEmail ?? this.pendingVerificationEmail),
      pendingMaskedEmail: clearPending
          ? null
          : (pendingMaskedEmail ?? this.pendingMaskedEmail),
      pendingPurpose: clearPending
          ? null
          : (pendingPurpose ?? this.pendingPurpose),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final Ref _ref;

  AuthController(this._repo, this._ref)
      : super(AuthState(isInitializing: true, isLoading: false)) {
    checkInitialAuth();
  }

  Future<void> checkInitialAuth() async {
    final token = await SecureStorageService.getToken();
    if (token == null || token.isEmpty) {
      state = AuthState(
        isInitializing: false,
        isLoading: false,
        isAuthenticated: false,
      );
      return;
    }

    try {
      final user = await _repo.getMe();
      if (user != null) {
        state = AuthState(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
        SocketClient.connect();
      } else {
        // Token was invalid/expired on server; clear stale credentials
        await SecureStorageService.clearAll();
        state = AuthState(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: false,
        );
      }
    } catch (_) {
      final localUserJson = await SecureStorageService.getUserRaw();
      if (localUserJson != null) {
        state = AuthState(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: true,
          user: jsonDecode(localUserJson),
        );
        SocketClient.connect();
      } else {
        state = AuthState(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: false,
        );
      }
    }
  }

  Future<void> _prepareCleanSession() async {
    _ref.read(friendsControllerProvider.notifier).reset();
    _ref.read(aiChatControllerProvider.notifier).reset();
    await LocalDatabaseHelper.wipeAllLocalData();
    SocketClient.disconnect();
  }

  Future<void> _activateAuthenticatedSession(Map<String, dynamic> user) async {
    state = AuthState(
      isInitializing: false,
      isLoading: false,
      isAuthenticated: true,
      user: user,
    );
    await SocketClient.connect();
    _ref.read(friendsControllerProvider.notifier).loadFriends();
    _ref.read(aiChatControllerProvider.notifier).init();
  }

  String _formatError(Object e) =>
      e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');

  Future<AuthActionResult> login(String identifier, String password) async {
    state = state.copyWith(
      isInitializing: false,
      isLoading: true,
      errorMessage: null,
      clearPending: true,
    );
    try {
      await _prepareCleanSession();
      final res = await _repo.login(identifier: identifier, password: password);

      if (res['requiresVerification'] == true) {
        state = state.copyWith(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: false,
          pendingVerificationEmail: res['email']?.toString(),
          pendingMaskedEmail:
              res['maskedEmail']?.toString() ?? res['email']?.toString(),
          pendingPurpose: res['purpose']?.toString() ?? 'LOGIN',
        );
        return AuthActionResult.requiresVerification;
      }

      await _activateAuthenticatedSession(
          Map<String, dynamic>.from(res['user'] as Map));
      return AuthActionResult.authenticated;
    } catch (e) {
      state = state.copyWith(
        isInitializing: false,
        isLoading: false,
        errorMessage: _formatError(e),
      );
      return AuthActionResult.failed;
    }
  }

  Future<AuthActionResult> register({
    String? email,
    String? phoneNumber,
    required String password,
    required String displayName,
    String? bio,
    String? companionName,
    String? companionGender,
  }) async {
    state = state.copyWith(
      isInitializing: false,
      isLoading: true,
      errorMessage: null,
      clearPending: true,
    );
    try {
      await _prepareCleanSession();
      final res = await _repo.register(
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        displayName: displayName,
        bio: bio,
        companionName: companionName,
        companionGender: companionGender,
      );

      if (res['requiresVerification'] == true) {
        state = state.copyWith(
          isInitializing: false,
          isLoading: false,
          isAuthenticated: false,
          pendingVerificationEmail: res['email']?.toString(),
          pendingMaskedEmail:
              res['maskedEmail']?.toString() ?? res['email']?.toString(),
          pendingPurpose: res['purpose']?.toString() ?? 'REGISTER',
        );
        return AuthActionResult.requiresVerification;
      }

      await _activateAuthenticatedSession(
          Map<String, dynamic>.from(res['user'] as Map));
      return AuthActionResult.authenticated;
    } catch (e) {
      state = state.copyWith(
        isInitializing: false,
        isLoading: false,
        errorMessage: _formatError(e),
      );
      return AuthActionResult.failed;
    }
  }

  Future<AuthActionResult> signInWithGoogle({
    String? companionName,
    String? companionGender,
  }) async {
    state = state.copyWith(
      isInitializing: false,
      isGoogleLoading: true,
      errorMessage: null,
      clearPending: true,
    );
    try {
      await _prepareCleanSession();
      final res = await _repo.signInWithGoogle(
        companionName: companionName,
        companionGender: companionGender,
      );

      if (res == null) {
        state = state.copyWith(isGoogleLoading: false);
        return AuthActionResult.cancelled;
      }

      await _activateAuthenticatedSession(
          Map<String, dynamic>.from(res['user'] as Map));
      return AuthActionResult.authenticated;
    } catch (e) {
      state = state.copyWith(
        isGoogleLoading: false,
        errorMessage: _formatError(e),
      );
      return AuthActionResult.failed;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _repo.verifyOtp(email: email, otp: otp);
      await _activateAuthenticatedSession(
          Map<String, dynamic>.from(res['user'] as Map));
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      );
      return false;
    }
  }

  Future<String?> resendOtp(String email) async {
    state = state.copyWith(errorMessage: null);
    try {
      final res = await _repo.resendOtp(email: email);
      return res['message']?.toString() ?? 'Verification code resent!';
    } catch (e) {
      state = state.copyWith(
        errorMessage: _formatError(e),
      );
      return null;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }

  void clearPendingVerification() {
    state = state.copyWith(clearPending: true, errorMessage: null);
  }

  Future<bool> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? phoneNumber,
  }) async {
    try {
      final updatedUser = await _repo.updateProfile(
        displayName: displayName,
        bio: bio,
        avatarUrl: avatarUrl,
        phoneNumber: phoneNumber,
      );
      state = state.copyWith(user: updatedUser);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: _formatError(e));
      return false;
    }
  }

  void updateUserProfile(Map<String, dynamic> updatedUser) {
    state = state.copyWith(user: updatedUser);
    SecureStorageService.saveUserRaw(jsonEncode(updatedUser));
  }

  Future<void> logout() async {
    SocketClient.disconnect();
    await _repo.logout();
    await LocalDatabaseHelper.wipeAllLocalData();
    _ref.read(friendsControllerProvider.notifier).reset();
    _ref.read(aiChatControllerProvider.notifier).reset();
    state = AuthState(isInitializing: false, isAuthenticated: false);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthController(repo, ref);
});
