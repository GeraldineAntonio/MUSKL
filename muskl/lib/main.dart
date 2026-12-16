import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/birthday_celebration_layer.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/api_auth_repository.dart';
import 'features/auth/auth_models.dart';
import 'features/app_update_dialog.dart';
import 'features/app_update_service.dart';
import 'features/notifications/push_notification_service.dart';

/// Permite cambiar el backend al compilar mediante MUSKL_API_URL.
const _apiUrl = String.fromEnvironment(
  'MUSKL_API_URL',
  defaultValue: 'https://muskl-api.onrender.com',
);
final apiAuthRepository = ApiAuthRepository(_apiUrl);
final pushNotificationService = PushNotificationService(apiAuthRepository);
final authController = AuthController(apiAuthRepository);
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final appTextScaleNotifier = ValueNotifier<double>(1.0);
final appThemeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
final birthdayGreetingNotifier = ValueNotifier<String?>(null);
const appPreferencesStorage = FlutterSecureStorage();
void _connectSessionUpdates() {
  apiAuthRepository.onSessionChanged = (session) {
    authController.updateSessionFromRepository(session);
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _restoreSavedPreferences();
  runApp(const MusklApp());
}

Future<void> _restoreSavedPreferences() async {
  try {
    final values = await Future.wait([
      appPreferencesStorage.read(key: 'app_text_scale'),
      appPreferencesStorage.read(key: 'app_theme_mode'),
    ]);
    final scale = double.tryParse(values[0] ?? '');
    if (scale != null && scale >= 0.7 && scale <= 1.1) {
      appTextScaleNotifier.value = scale == 0.8 ? 0.7 : scale;
    }
    if (values[1] == 'light') appThemeModeNotifier.value = ThemeMode.light;
  } catch (_) {
    // Preferences are optional; the app starts with its default appearance.
  }
}

class MusklApp extends StatefulWidget {
  const MusklApp({super.key});

  @override
  State<MusklApp> createState() => _MusklAppState();
}

class _MusklAppState extends State<MusklApp> with WidgetsBindingObserver {
  final _router = buildRouter(authController);
  final _appUpdateService = AppUpdateService();
  StreamSubscription<(String, String)>? _pushSubscription;
  StreamSubscription<void>? _appUpdateSubscription;
  String? _birthdayCheckKey;
  bool _checkingAppUpdate = false;
  bool _showingAppUpdate = false;
  bool _promptingEntryPermissions = false;
  bool _syncingGrantedPushPermission = false;
  int? _promptedUpdateBuild;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectSessionUpdates();
    authController.addListener(_onSessionChanged);
    _pushSubscription = pushNotificationService.foregroundNotifications.listen(
      (notification) => rootScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('${notification.$1}\n${notification.$2}')),
      ),
    );
    _appUpdateSubscription = pushNotificationService.appUpdateEvents.listen(
      (_) => unawaited(_checkForAppUpdate()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_requestEntryPermissionsOnce().then((_) {
        _checkForAppUpdate();
      }));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_requestEntryPermissionsOnce().then((_) {
        _checkForAppUpdate();
      }));
    }
  }

  Future<void> _checkForAppUpdate() async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        _checkingAppUpdate ||
        _showingAppUpdate ||
        _promptingEntryPermissions) {
      return;
    }
    _checkingAppUpdate = true;
    try {
      final release = await _appUpdateService.latestUpdate();
      if (!mounted ||
          release == null ||
          _promptedUpdateBuild == release.buildNumber) {
        return;
      }
      final context = appNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      _promptedUpdateBuild = release.buildNumber;
      _showingAppUpdate = true;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppUpdateDialog(release: release),
      );
    } catch (_) {
      // Checking for a release must not block opening or using MUSKL.
    } finally {
      _checkingAppUpdate = false;
      _showingAppUpdate = false;
    }
  }

  void _onSessionChanged() {
    final session = authController.session;
    unawaited(pushNotificationService.syncSession(session));
    if (session == null) {
      _birthdayCheckKey = null;
      birthdayGreetingNotifier.value = null;
      return;
    }
    unawaited(_registerEntryPermissionOnLogin());
    unawaited(_checkBirthday(session));
  }

  Future<void> _requestEntryPermissionsOnce() async {
    const promptKey = 'app_entry_permissions_prompted_v1';
    if (_promptingEntryPermissions ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _promptingEntryPermissions = true;
    try {
      const permissions = MethodChannel('mx.muskl.muskl/permissions');
      if (await appPreferencesStorage.read(key: promptKey) == 'true') return;
      final isFreshInstall =
          await permissions.invokeMethod<bool>('isFreshInstall') ?? false;
      if (!isFreshInstall) {
        // App updates preserve the user's existing setup and never reopen the
        // first-install permission flow.
        await appPreferencesStorage.write(key: promptKey, value: 'true');
        return;
      }
      while (mounted) {
        final notificationsAllowed =
            await pushNotificationService.hasNotificationPermission();
        final cameraAllowed =
            await permissions.invokeMethod<bool>('isCameraPermissionGranted') ??
                false;
        if (notificationsAllowed && cameraAllowed) {
          final wasPermissionGranted = await appPreferencesStorage.read(
              key: 'app_notifications_permission_granted');
          await appPreferencesStorage.write(key: promptKey, value: 'true');
          await appPreferencesStorage.write(
              key: 'app_notifications_permission_granted', value: 'true');
          await appPreferencesStorage.write(
              key: 'app_camera_permission_granted', value: 'true');
          if (wasPermissionGranted != 'true') {
            await appPreferencesStorage.write(
                key: 'app_push_registration_pending', value: 'true');
          }
          if (authController.session != null) {
            unawaited(_registerEntryPermissionOnLogin());
          }
          return;
        }

        final missing = [
          if (!notificationsAllowed) 'notificaciones',
          if (!cameraAllowed) 'cámara',
        ].join(' y ');
        final context = appNavigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        final action = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => PopScope(
            canPop: false,
            child: AlertDialog(
              title: const Text('Activa los permisos'),
              content: Text(
                'Para usar MUSKL, activa el permiso de $missing. Puedes volver a intentarlo o abrir los ajustes del teléfono.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, 'settings'),
                  child: const Text('Abrir ajustes'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, 'retry'),
                  child: const Text('Activar permisos'),
                ),
              ],
            ),
          ),
        );
        if (action == 'settings') {
          await permissions.invokeMethod<void>('openAppSettings');
          return;
        }
        if (action != 'retry') return;
        if (!notificationsAllowed) {
          await pushNotificationService.requestNotificationPermission();
        }
        if (!cameraAllowed) {
          final allowed =
              await permissions.invokeMethod<bool>('requestCameraPermission') ??
                  false;
          await appPreferencesStorage.write(
            key: 'app_camera_permission_granted',
            value: allowed ? 'true' : 'false',
          );
        }
      }
    } catch (_) {
      // A configuration error should not make the application crash-loop.
    } finally {
      _promptingEntryPermissions = false;
    }
  }

  Future<void> _registerEntryPermissionOnLogin() async {
    const pendingKey = 'app_push_registration_pending';
    if (_syncingGrantedPushPermission ||
        !pushNotificationService.hasFirebaseConfiguration) {
      return;
    }
    _syncingGrantedPushPermission = true;
    try {
      final pending = await appPreferencesStorage.read(key: pendingKey);
      final notificationPermission = await appPreferencesStorage.read(
        key: 'app_notifications_permission_granted',
      );
      if (pending != 'true' || notificationPermission != 'true') return;
      await pushNotificationService.enablePushNotifications();
      await appPreferencesStorage.delete(key: pendingKey);
    } catch (_) {
      // Retry at the next session update if the network is temporarily down.
    } finally {
      _syncingGrantedPushPermission = false;
    }
  }

  Future<void> _checkBirthday(Session session) async {
    if (session.role != UserRole.client) {
      birthdayGreetingNotifier.value = null;
      return;
    }
    final userKey = session.userId ?? session.memberNumber ?? 'client';
    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final checkKey = '$userKey:$todayKey';
    if (_birthdayCheckKey == checkKey) return;
    _birthdayCheckKey = checkKey;
    try {
      final profile = await authController.clientDashboard();
      final birthDate =
          DateTime.tryParse(profile['birth_date']?.toString() ?? '');
      final membershipStarted =
          DateTime.tryParse(profile['membership_started_on']?.toString() ?? '');
      final serverToday =
          DateTime.tryParse(profile['today']?.toString() ?? '') ?? today;
      if (authController.session?.userId != session.userId) return;
      final serverTodayKey =
          '${serverToday.year}-${serverToday.month.toString().padLeft(2, '0')}-${serverToday.day.toString().padLeft(2, '0')}';
      final greetings = <String>[];
      var anniversaryYears = 0;
      if (birthDate != null &&
          birthDate.month == serverToday.month &&
          birthDate.day == serverToday.day) {
        final greetingKey = 'birthday_greeting_$userKey';
        if (await appPreferencesStorage.read(key: greetingKey) !=
            serverTodayKey) {
          await appPreferencesStorage.write(
              key: greetingKey, value: serverTodayKey);
          greetings.add('cumpleaños');
        }
      }
      if (membershipStarted != null &&
          membershipStarted.isBefore(serverToday) &&
          membershipStarted.month == serverToday.month &&
          membershipStarted.day == serverToday.day) {
        final years = serverToday.year - membershipStarted.year;
        final anniversaryKey = 'gym_anniversary_greeting_$userKey';
        if (years > 0 &&
            await appPreferencesStorage.read(key: anniversaryKey) !=
                serverTodayKey) {
          await appPreferencesStorage.write(
              key: anniversaryKey, value: serverTodayKey);
          anniversaryYears = years;
          greetings.add('aniversario');
        }
      }
      if (greetings.isEmpty) return;
      final firstName = (profile['first_name'] ?? '').toString().trim();
      final anniversaryText =
          'aniversario de $anniversaryYears ${anniversaryYears == 1 ? 'año' : 'años'} en MUSKL';
      final greetingText = greetings.length == 2
          ? '¡Feliz cumpleaños y feliz $anniversaryText!'
          : greetings.single == 'cumpleaños'
              ? '¡Feliz cumpleaños!'
              : '¡Feliz $anniversaryText!';
      birthdayGreetingNotifier.value = firstName.isEmpty
          ? '$greetingText Que tengas un día increíble.'
          : greetings.length == 1 && greetings.single == 'cumpleaños'
              ? '¡Feliz cumpleaños, $firstName! Que tengas un día increíble.'
              : '$greetingText $firstName. ¡Gracias por entrenar con nosotros!';
    } catch (_) {
      // Birthday effects are optional and must not interrupt app startup.
      _birthdayCheckKey = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    authController.removeListener(_onSessionChanged);
    _pushSubscription?.cancel();
    _appUpdateSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeModeNotifier,
        builder: (context, themeMode, _) {
          AppColors.isLightMode = themeMode == ThemeMode.light;
          return ValueListenableBuilder<double>(
            valueListenable: appTextScaleNotifier,
            builder: (context, textScale, _) => MaterialApp.router(
                title: 'MUSKL',
                debugShowCheckedModeBanner: false,
                scaffoldMessengerKey: rootScaffoldMessengerKey,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: themeMode,
                themeAnimationDuration: Duration.zero,
                routerConfig: _router,
                builder: (context, child) {
                  final media = MediaQuery.of(context);
                  final systemScale = media.textScaler.scale(1);
                  final effectiveScale =
                      (systemScale * textScale).clamp(0.65, 1.5).toDouble();
                  return MediaQuery(
                    data: media.copyWith(
                      textScaler: TextScaler.linear(effectiveScale),
                    ),
                    child: BirthdayCelebrationLayer(
                      greeting: birthdayGreetingNotifier,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  );
                }),
          );
        });
  }
}
