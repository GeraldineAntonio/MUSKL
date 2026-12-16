import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../auth/api_auth_repository.dart';
import '../auth/auth_models.dart';

/// FCM is optional until the Firebase app values are supplied at build time.
/// This keeps the rest of the app usable in local/demo builds.
class PushNotificationService {
  PushNotificationService(this._repository);

  static const _nativeNotifications =
      MethodChannel('mx.muskl.muskl/notifications');

  final ApiAuthRepository _repository;
  Future<bool>? _initializing;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedMessageSubscription;
  final _foregroundNotifications =
      StreamController<(String, String)>.broadcast();
  final _appUpdateEvents = StreamController<void>.broadcast();
  final _openedNotifications =
      StreamController<Map<String, String>>.broadcast();

  Stream<(String, String)> get foregroundNotifications =>
      _foregroundNotifications.stream;
  Stream<void> get appUpdateEvents => _appUpdateEvents.stream;
  Stream<Map<String, String>> get openedNotifications =>
      _openedNotifications.stream;

  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _senderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');

  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  String get _activeApiKey =>
      _isIOS ? (_iosApiKey.isEmpty ? _apiKey : _iosApiKey) : _apiKey;
  String get _activeAppId => _isIOS ? _iosAppId : _appId;

  bool get isConfigured =>
      _activeApiKey.isNotEmpty &&
      _activeAppId.isNotEmpty &&
      _senderId.isNotEmpty &&
      _projectId.isNotEmpty;

  bool get hasFirebaseConfiguration => isConfigured;

  Future<bool> _initialize() async {
    if (!isConfigured) return false;
    final running = _initializing;
    if (running != null) return running;
    final task = _initializeFirebase();
    _initializing = task;
    try {
      return await task;
    } finally {
      _initializing = null;
    }
  }

  Future<bool> _initializeFirebase() async {
    try {
      _nativeNotifications.setMethodCallHandler((call) async {
        if (call.method == 'opened' && call.arguments is Map) {
          _openedNotifications.add(Map<String, String>.from(
            (call.arguments as Map).map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          ));
        }
      });
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: _activeApiKey,
            appId: _activeAppId,
            messagingSenderId: _senderId,
            projectId: _projectId,
            iosBundleId: _isIOS
                ? (_iosBundleId.isEmpty ? 'mx.muskl.muskl' : _iosBundleId)
                : null,
          ),
        );
      }
      if (_isIOS) {
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      _tokenSubscription ??= FirebaseMessaging.instance.onTokenRefresh.listen(
        (token) => unawaited(_refreshToken(token)),
      );
      _messageSubscription ??= FirebaseMessaging.onMessage.listen((message) {
        final isAppUpdate = message.data['type'] == 'app_update';
        if (isAppUpdate) {
          _appUpdateEvents.add(null);
        }
        final notification = message.notification;
        if (notification == null) return;
        if (!isAppUpdate &&
            !_isIOS &&
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android) {
          unawaited(_showAndroidForegroundNotification(
            notification.title ?? 'MUSKL',
            notification.body ?? 'Tienes un aviso nuevo.',
            message.data,
          ));
        }
        if (!isAppUpdate) {
          _foregroundNotifications.add((
            notification.title ?? 'MUSKL',
            notification.body ?? 'Tienes un recordatorio de entrenamiento.',
          ));
        }
      });
      _openedMessageSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      _handleOpenedMessage(initialMessage);
      try {
        final nativeInitial = await _nativeNotifications
            .invokeMapMethod<String, String>('getOpenedNotification');
        if (nativeInitial != null && nativeInitial.isNotEmpty) {
          _openedNotifications.add(nativeInitial);
        }
      } catch (_) {
        // This method is available only on the Android host app.
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  void _handleOpenedMessage(RemoteMessage? message) {
    if (message == null) return;
    if (message.data['type'] == 'app_update') {
      _appUpdateEvents.add(null);
      return;
    }
    if (message.data['kind'] == 'gym_announcement') {
      _openedNotifications.add(Map<String, String>.fromEntries(
        message.data.entries
            .map((entry) => MapEntry(entry.key, entry.value.toString())),
      ));
    }
  }

  Future<void> _showAndroidForegroundNotification(
      String title, String body, Map<String, dynamic> data) async {
    try {
      await _nativeNotifications.invokeMethod<void>('show', {
        'title': title,
        'body': body,
        for (final entry in data.entries) entry.key: entry.value.toString(),
      });
    } catch (_) {
      // El mensaje sigue apareciendo dentro de la app si el canal nativo falla.
    }
  }

  Future<void> syncSession(Session? session) async {
    if (session == null || !await _initialize()) return;
    try {
      final enabled = await _repository.getPushNotificationsEnabled();
      if (!enabled) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) await _saveToken(token);
    } catch (_) {
      // Push setup should never prevent login or session restoration.
    }
  }

  Future<bool> getPushNotificationsEnabled() =>
      _repository.getPushNotificationsEnabled();

  /// Requests notification permission before sign-in; the token is registered
  /// with the backend later, once there is an authenticated account.
  Future<bool> requestNotificationPermission() async {
    if (!isConfigured || !await _initialize()) return false;
    final permission = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return permission.authorizationStatus == AuthorizationStatus.authorized ||
        permission.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<bool> hasNotificationPermission() async {
    if (!isConfigured || !await _initialize()) return false;
    final permission =
        await FirebaseMessaging.instance.getNotificationSettings();
    return permission.authorizationStatus == AuthorizationStatus.authorized ||
        permission.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<void> enableClientReminders() async {
    await _requestPermissionAndRegisterToken();
    await _repository.setClientPushReminders(true);
  }

  Future<void> enablePushNotifications() async {
    await _requestPermissionAndRegisterToken();
    await _repository.setPushNotificationsEnabled(true);
  }

  Future<void> _requestPermissionAndRegisterToken() async {
    if (!isConfigured) {
      throw const AuthException(
        AuthErrorType.server,
        'Faltan los datos de Firebase para activar notificaciones push.',
      );
    }
    if (!await _initialize()) {
      throw const AuthException(
        AuthErrorType.server,
        'Firebase no pudo inicializar las notificaciones. Instala una APK compilada con la configuración Firebase de MUSKL e inténtalo de nuevo.',
      );
    }
    if (!await requestNotificationPermission()) {
      throw const AuthException(
        AuthErrorType.server,
        'Permite las notificaciones de MUSKL en los ajustes del teléfono.',
      );
    }
    if (_isIOS) {
      String? apnsToken;
      for (var attempt = 0; attempt < 20 && apnsToken == null; attempt++) {
        apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      }
      if (apnsToken == null) {
        throw const AuthException(
          AuthErrorType.server,
          'No se pudo conectar con Apple Push Notifications. Revisa la configuración APNs de Firebase e inténtalo de nuevo en un iPhone.',
        );
      }
    }
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) {
      throw const AuthException(
        AuthErrorType.server,
        'No se pudo registrar este teléfono para recibir notificaciones.',
      );
    }
    await _saveToken(token);
  }

  Future<void> disableClientReminders() =>
      _repository.setClientPushReminders(false);

  Future<void> disablePushNotifications() =>
      _repository.setPushNotificationsEnabled(false);

  Future<void> _refreshToken(String token) async {
    try {
      if (await _repository.getPushNotificationsEnabled()) {
        await _saveToken(token);
      }
    } catch (_) {}
  }

  Future<void> _saveToken(String token) => _repository.registerClientPushToken(
        token: token,
        platform:
            defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      );
}
