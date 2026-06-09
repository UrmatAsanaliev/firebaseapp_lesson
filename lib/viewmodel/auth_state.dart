import 'package:firebase_app/model/data/user_model.dart';

abstract class AuthState {}

// Начальное состояние — проверяем сессию
class AuthInitial extends AuthState {}

// Идёт загрузка (вход / регистрация)
class AuthLoading extends AuthState {}

// Пользователь успешно авторизован
class AuthAuthenticated extends AuthState {
  final UserModel user;
  AuthAuthenticated(this.user);
}

// Пользователь не авторизован
class AuthUnauthenticated extends AuthState {}

// Ошибка авторизации
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

// Пришло push-уведомление в foreground — BlocListener покажет SnackBar
class NotificationLoaded extends AuthState {
  final String title;
  final String body;
  NotificationLoaded(this.title, this.body);
}
