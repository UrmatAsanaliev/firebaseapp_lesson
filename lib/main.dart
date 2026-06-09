import 'package:firebase_app/firebase_options.dart';
import 'package:firebase_app/model/repo/user_repository.dart';
import 'package:firebase_app/view/auth_wrapper.dart';
import 'package:firebase_app/viewmodel/auth_bloc.dart';
import 'package:firebase_app/viewmodel/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Обработчик фоновых уведомлений — обязательно top-level функция (не метод класса).
// Вызывается системой когда приложение свёрнуто или закрыто.
// @pragma нужен чтобы компилятор не вырезал функцию при tree-shaking.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Инициализируем Firebase заново — в фоне это отдельный изолят
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Здесь можно сохранить уведомление в локальную БД, показать local notification и т.д.
  debugPrint('Фоновое уведомление: ${message.notification?.title}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Регистрируем обработчик ДО runApp — иначе фоновые уведомления потеряются
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final authRepo = FirebaseAuthRepository();

  runApp(
    BlocProvider(
      create: (_) => AuthBloc(repo: authRepo)..add(AuthStarted()),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}
