import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_api.dart';
import '../data/token_storage.dart';
import '../models/user_model.dart';

class AuthState {
  final UserModel? user;

  const AuthState({this.user});

  bool get isAuthenticated => user != null;
  bool get isAdmin => user?.isAdmin ?? false;
}

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi();
});

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  late final AuthApi _authApi;

  @override
  Future<AuthState> build() async {
    _authApi = ref.read(authApiProvider);

    final accessToken = await TokenStorage.getAccessToken();
    final refreshToken = await TokenStorage.getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      return const AuthState();
    }

    try {
      final user = await _authApi.getProfile();

      return AuthState(user: user);
    } catch (_) {
      await TokenStorage.clearTokens();
      return const AuthState();
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final session = await _authApi.login(email: email, password: password);

      return AuthState(user: session.user);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final session = await _authApi.register(
        name: name,
        email: email,
        password: password,
      );

      return AuthState(user: session.user);
    });
  }

  Future<void> logout() async {
    try {
      await _authApi.logout();
    } finally {
      state = const AsyncData(AuthState());
    }
  }

  Future<void> refreshProfile() async {
    state = await AsyncValue.guard(() async {
      final user = await _authApi.getProfile();
      return AuthState(user: user);
    });
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
  }) async {
    final user = await _authApi.updateProfile(name: name, email: email);
    state = AsyncData(AuthState(user: user));
    return user;
  }
}
