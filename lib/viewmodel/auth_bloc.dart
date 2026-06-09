import 'package:firebase_app/model/repo/user_repository.dart';
import 'package:firebase_app/viewmodel/auth_event.dart';
import 'package:firebase_app/viewmodel/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc({required AuthRepository repo})
      : _repo = repo,
        super(AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignOutRequested>(_onSignOut);
    on<NotificationReceived>(_onNotification);
  }

  // Foreground уведомление — передаём title + body в состояние.
  // BlocListener в auth_wrapper покажет SnackBar и вернётся к предыдущему экрану.
  Future<void> _onNotification(
      NotificationReceived event, Emitter<AuthState> emit) async {
    emit(NotificationLoaded(event.title, event.body));
  }

  Future<void> _onStarted(
      AuthStarted event, Emitter<AuthState> emit) async {
    // emit.forEach слушает authStateChanges бесконечно.
    // Когда пользователь входит/выходит — состояние меняется автоматически.
    await emit.forEach(
      _repo.authStateChanges,
      onData: (user) {
        if (user != null) {
          // Сохраняем FCM-токен при каждом входе (в т.ч. восстановление сессии).
          // Токен может обновиться после переустановки — лучше обновлять при каждом старте.
          _repo.saveUserToken();
          return AuthAuthenticated(user);
        }
        return AuthUnauthenticated();
      },
    );
  }

  Future<void> _onSignIn(
      AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _repo.signIn(event.email, event.password);
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapError(e.code)));
    }
  }

  Future<void> _onSignUp(
      AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _repo.signUp(event.email, event.password);
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapError(e.code)));
    }
  }

  Future<void> _onSignOut(
      AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _repo.signOut();
  }

  String _mapError(String code) {
    return switch (code) {
      // Firebase Auth v6+ возвращает 'invalid-credential' вместо отдельных кодов
      'invalid-credential' => 'Неверный email или пароль',
      'user-not-found' => 'Пользователь не найден', // исправлена опечатка fount→found
      'wrong-password' => 'Неверный пароль',
      'email-already-in-use' => 'Email уже занят',
      'weak-password' => 'Слишком простой пароль (минимум 6 символов)',
      'invalid-email' => 'Неверный формат email',
      'network-request-failed' => 'Нет интернет-соединения',
      _ => 'Что-то пошло не так. Попробуйте ещё раз',
    };
  }
}
