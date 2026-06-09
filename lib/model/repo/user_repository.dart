import 'package:firebase_app/model/data/user_model.dart';
import 'package:firebase_app/model/repo/firestore_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

abstract class AuthRepository {
  Stream<UserModel?> get authStateChanges;
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password);
  Future<void> signOut();
  Future<void> saveUserToken();
}

class FirebaseAuthRepository implements AuthRepository {
  final _auth = FirebaseAuth.instance;
  final FirestoreDatasource datasource = FirestoreDatasource();

  @override
  Future<void> saveUserToken() async {
    // Проверяем что пользователь залогинен — без UID некуда сохранять токен
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      debugPrint('saveUserToken: пользователь не авторизован, пропускаем');
      return;
    }

    // getToken() может вернуть null если нет разрешения или нет интернета
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) {
      debugPrint('saveUserToken: FCM токен не получен');
      return;
    }

    // Создаём модель с реальным UID текущего пользователя (раньше был захардкожен "123")
    final user = UserModel(
      uid: currentUser.uid,
      email: currentUser.email,
      displayName: currentUser.displayName,
      fcmToken: token,
    );

    try {
      await datasource.saveToken(user);
      debugPrint('FCM токен сохранён для ${currentUser.uid}');
    } catch (e) {
      // Если Firestore вернул PERMISSION_DENIED — правила не настроены.
      // Приложение не крашится, просто логируем.
      debugPrint('Ошибка сохранения токена: $e');
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _auth.authStateChanges().map(
      (user) => user != null ? UserModel.fromFirebase(user) : null,
    );
  }

  @override
  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return UserModel.fromFirebase(cred.user!);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<UserModel> signUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return UserModel.fromFirebase(cred.user!);
  }
}
