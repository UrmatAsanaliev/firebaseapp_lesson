import 'package:firebase_app/viewmodel/auth_bloc.dart';
import 'package:firebase_app/viewmodel/auth_event.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationService {
  // initialize — async, чтобы дождаться requestPermission перед подпиской
  static Future<void> initialize(BuildContext context) async {
    // Запрашиваем разрешение у пользователя.
    // Без этого на iOS уведомления не придут вообще,
    // на Android 13+ (API 33) тоже требуется явное разрешение.
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('FCM разрешение: ${settings.authorizationStatus}');

    // Уведомление пришло пока приложение открыто (foreground)
    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? '';
      final body = message.notification?.body ?? '';

      debugPrint('Foreground уведомление: $title — $body');

      // Отправляем событие в BLoC — он покажет SnackBar через BlocListener
      if (context.mounted) {
        context.read<AuthBloc>().add(NotificationReceived(title, body));
      }
    });

    // Пользователь нажал на уведомление когда приложение было свёрнуто
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final productId = message.data['product_id'];
      debugPrint('Открыто через уведомление, product_id: $productId');

      // Навигация по productId — расширь по мере необходимости
      if (context.mounted && productId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Открыт продукт: $productId')),
        );
      }
    });

    // Уведомление, из которого приложение было запущено (terminated state)
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      final productId = initialMessage.data['product_id'];
      debugPrint('Запуск из уведомления, product_id: $productId');
    }
  }
}
