abstract class AuthEvent {}

// Проверка текущей сессии при старте приложения
class AuthStarted extends AuthEvent {}

// Запрос на вход
class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignInRequested(this.email, this.password);
}

// Запрос на регистрацию
class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignUpRequested(this.email, this.password);
}

// Выйти из аккаунта
class AuthSignOutRequested extends AuthEvent {}

// Входящее push-уведомление (foreground)
class NotificationReceived extends AuthEvent {
  final String title;
  final String body;
  NotificationReceived(this.title, this.body);
}
