import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/api/api_client.dart';
import '../../../auth/data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

// Current user state
class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? user;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? user,
  }) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        user: user ?? this.user,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await _repo.isLoggedIn();
    if (loggedIn) {
      const storage = FlutterSecureStorage();
      final name = await storage.read(key: 'user_name');
      final email = await storage.read(key: 'user_email');
      final role = await storage.read(key: 'user_role');
      state = state.copyWith(
        isLoggedIn: true,
        user: {'full_name': name, 'email': email, 'role': role},
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.login(email: email, password: password);
      state = state.copyWith(isLoggedIn: true, isLoading: false, user: data['user'] as Map<String, dynamic>?);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _parseError(e));
      return false;
    }
  }

  Future<bool> register(String email, String password, String fullName, String role) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.register(email: email, password: password, fullName: fullName, role: role);
      state = state.copyWith(isLoggedIn: true, isLoading: false, user: data['user'] as Map<String, dynamic>?);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _parseError(e));
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState();
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('EMAIL_EXISTS')) return 'البريد الإلكتروني مسجّل مسبقاً';
    if (e.toString().contains('INVALID_CREDENTIALS')) return 'البريد أو كلمة المرور غير صحيحة';
    if (e.toString().contains('SocketException')) return 'تحقق من اتصالك بالإنترنت';
    return 'حدث خطأ، حاول مرة أخرى';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);
