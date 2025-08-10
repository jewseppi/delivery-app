import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import '../../models/user.dart';

// Auth Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthBootstrapRequested extends AuthEvent {
  const AuthBootstrapRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {}

// Auth States
enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final String? error;
  final bool isLoading;

  const AuthState._({
    this.status = AuthStatus.unknown,
    this.user,
    this.error,
    this.isLoading = false,
  });

  const AuthState.unknown() : this._();
  const AuthState.authenticated(User user)
      : this._(status: AuthStatus.authenticated, user: user);
  const AuthState.unauthenticated()
      : this._(status: AuthStatus.unauthenticated);
  const AuthState.loading()
      : this._(status: AuthStatus.loading, isLoading: true);

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState._(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [status, user, error, isLoading];
}

// Auth BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio;
  final SharedPreferences _prefs;

  AuthBloc({required Dio dio, required SharedPreferences prefs})
      : _dio = dio,
        _prefs = prefs,
        super(const AuthState.unknown()) {
    on<AuthBootstrapRequested>(_onBootstrapRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);

    // Kick off initial auth check via event (safe place to emit)
    add(const AuthBootstrapRequested());
  }

  Future<void> _onBootstrapRequested(
      AuthBootstrapRequested event, Emitter<AuthState> emit) async {
    // Optional: show splash
    // emit(const AuthState.loading());

    final token = _prefs.getString('auth_token');

    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';

      // TODO: If you have a /me endpoint, verify token & load user here:
      // try {
      //   final me = await _dio.get('http://localhost:3000/auth/me');
      //   final user = User.fromJson(me.data);
      //   emit(AuthState.authenticated(user));
      //   return;
      // } catch (_) {
      //   // token invalid -> fall through to unauthenticated
      //   await _prefs.remove('auth_token');
      //   _dio.options.headers.remove('Authorization');
      // }

      // Without a /me check we can’t trust the token -> stay logged out for now
      emit(const AuthState.unauthenticated());
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onLoginRequested(
      AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());

    try {
      final response = await _dio.post(
        'http://localhost:3000/auth/login',
        data: {
          'email': event.email,
          'password': event.password,
        },
      );

      final token = response.data['token'] as String?;
      final userData = response.data['user'];
      if (token == null) {
        throw DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          error: 'Missing token in response',
        );
      }

      final user = User.fromJson(userData);
      await _prefs.setString('auth_token', token);
      _dio.options.headers['Authorization'] = 'Bearer $token';

      emit(AuthState.authenticated(user));
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
        isLoading: false,
      ));
    }
  }

  Future<void> _onLogoutRequested(
      AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _prefs.remove('auth_token');
    _dio.options.headers.remove('Authorization');
    emit(const AuthState.unauthenticated());
  }
}