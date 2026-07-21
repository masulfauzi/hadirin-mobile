import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/features/auth/data/auth_repository.dart';
import 'package:hadirin_mobile/features/auth/models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

sealed class AuthState {
  const AuthState();
}

class AuthChecking extends AuthState {
  const AuthChecking();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserModel user;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthChecking();

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> checkSession() async {
    final hasToken = await _repository.hasToken();
    if (!hasToken) {
      state = const AuthUnauthenticated();
      return;
    }
    final user = await _repository.getCachedUser();
    state = user != null
        ? AuthAuthenticated(user)
        : const AuthUnauthenticated();
  }

  Future<void> login({required String email, required String password}) async {
    final user = await _repository.login(email: email, password: password);
    state = AuthAuthenticated(user);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthUnauthenticated();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
