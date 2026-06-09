import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_app/core/notification_service.dart';
import 'package:firebase_app/view/home_page.dart';
import 'package:firebase_app/view/login_page.dart';
import 'package:firebase_app/viewmodel/auth_bloc.dart';
import 'package:firebase_app/viewmodel/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  StreamSubscription? _deepLinkSub;
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    // addPostFrameCallback — ждём первый кадр, чтобы context был полностью готов
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotifications();
      _listenDeepLinks();
    });
  }

  Future<void> _initNotifications() async {
    // initialize — async, запрашивает разрешение и подписывается на FCM
    await NotificationService.initialize(context);
  }

  void _listenDeepLinks() {
    _deepLinkSub = _appLinks.uriLinkStream.listen((Uri uri) {
      if (!mounted) return;

      // Извлекаем последний сегмент пути как productId
      final productId = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : null;

      debugPrint('Deep link получен: $uri, productId: $productId');

      // Навигация по deep link — расширь когда появится экран продукта
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Открыт продукт: $productId')),
      );
    });
  }

  @override
  void dispose() {
    _deepLinkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      // listenWhen и buildWhen разделяют логику:
      // listener реагирует на уведомления (показывает SnackBar),
      // builder реагирует только на смену экрана (auth state).
      listenWhen: (prev, curr) =>
          curr is NotificationLoaded || curr is AuthError,
      listener: (context, state) {
        if (state is NotificationLoaded) {
          // Показываем уведомление поверх текущего экрана — не меняем навигацию
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.title.isNotEmpty)
                    Text(
                      state.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  if (state.body.isNotEmpty) Text(state.body),
                ],
              ),
              backgroundColor: const Color(0xFF6750A4),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      // buildWhen: не перестраиваем дерево при уведомлении —
      // иначе NotificationLoaded не совпадёт ни с одним if и откроется LoginPage
      buildWhen: (prev, curr) => curr is! NotificationLoaded,
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is AuthAuthenticated) {
          return HomePage(user: state.user);
        }

        return const LoginPage();
      },
    );
  }
}
