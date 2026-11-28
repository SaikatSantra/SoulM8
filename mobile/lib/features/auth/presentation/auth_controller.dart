import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/storage/local_database.dart';
import '../../../core/network/socket_client.dart';
import '../../friends/presentation/friends_controller.dart';
import '../../ai_companion/presentation/ai_chat_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

enum AuthActionResult { authenticated, requiresVerification, failed }

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final Map<String, dynamic>? user;
  final String? errorMessage;
  final String? pendingVerificationEmail;
  final String? pendingMaskedEmail;
  final String? pendingPurpose;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.errorMessage,
    this.pendingVerificationEmail,
    this.pendingMaskedEmail,
    this.pendingPurpose,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    Map<String, dynamic>? user,
    String? errorMessage,
    String? pendingVerificationEmail,
    String? pendingMaskedEmail,
    String? pendingPurpose,
    bool clearPending = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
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

  AuthController(this._repo, this._ref) : super(AuthState(isLoading: true)) {
    checkInitialAuth();
  }

  Future<void> checkInitialAuth() async {
    final token = await SecureStorageService.getToken();
    if (token == null) {
      state = AuthState(isLoading: false, isAuthenticated: false);
      return;
    }

    try {
      final user = await _repo.getMe();
      if (user != null) {
        state = AuthState(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
        SocketClient.connect();
      } else {
        state = AuthState(isLoading: false, isAuthenticated: false);
      }
    } catch (_) {
      final localUserJson = await SecureStorageService.getUserRaw();
      if (localUserJson != null) {
        state = AuthState(
          isLoading: false,
          isAuthenticated: true,
          user: jsonDecode(localUserJson),
        );
        SocketClient.connect();
      } else {
        state = AuthState(isLoading: false, isAuthenticated: false);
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
      isLoading: false,
      isAuthenticated: true,
      user: user,
    );
    await SocketClient.connect();
    _ref.read(friendsControllerProvider.notifier).loadFriends();
    _ref.read(aiChatControllerProvider.notifier).loadHistory();
  }

  Future<AuthActionResult> login(String identifier, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null, clearPending: true);
    try {
      await _prepareCleanSession();
      final res = await _repo.login(identifier: identifier, password: password);

      if (res['requiresVerification'] == true) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          pendingVerificationEmail: res['email']?.toString(),
          pendingMaskedEmail: res['maskedEmail']?.toString() ?? res['email']?.toString(),
          pendingPurpose: res['purpose']?.toString() ?? 'LOGIN',
        );
        return AuthActionResult.requiresVerification;
      }

      await _activateAuthenticatedSession(Map<String, dynamic>.from(res['user'] as Map));
      return AuthActionResult.authenticated;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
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
    state = state.copyWith(isLoading: true, errorMessage: null, clearPending: true);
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
          isLoading: false,
          isAuthenticated: false,
          pendingVerificationEmail: res['email']?.toString(),
          pendingMaskedEmail: res['maskedEmail']?.toString() ?? res['email']?.toString(),
          pendingPurpose: res['purpose']?.toString() ?? 'REGISTER',
        );
        return AuthActionResult.requiresVerification;
      }

      await _activateAuthenticatedSession(Map<String, dynamic>.from(res['user'] as Map));
      return AuthActionResult.authenticated;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return AuthActionResult.failed;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _repo.verifyOtp(email: email, otp: otp);
      await _activateAuthenticatedSession(Map<String, dynamic>.from(res['user'] as Map));
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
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
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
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
      state = state.copyWith(errorMessage: e.toString().replaceAll('Exception: ', ''));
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
    state = AuthState(isAuthenticated: false);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthController(repo, ref);
});
