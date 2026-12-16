import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/birthday_celebration_layer.dart';
import '../core/widgets/muskl_bottom_nav.dart';
import '../core/widgets/muskl_button.dart';
import '../core/widgets/muskl_card.dart';
import '../core/widgets/exercise_preview.dart';
import '../core/widgets/password_strength.dart';
import '../core/widgets/profile_photo_avatar.dart';
import 'auth/auth_models.dart';
import 'client_home_content.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final elapsed = Stopwatch()..start();
    await authController.restoreSession();
    const minimumSplashTime = Duration(milliseconds: 900);
    final remaining = minimumSplashTime - elapsed.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
    if (mounted && authController.session == null) context.go('/welcome');
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bgDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: 0.24,
              child: Image.asset(
                'assets/images/splash_loading.jpg',
                fit: BoxFit.cover,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(12, 11, 13, 0.48),
                    Color.fromRGBO(12, 11, 13, 0.72),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(Icons.fitness_center,
                          color: AppColors.white, size: 46),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/splash.jpg',
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: .52),
            colorBlendMode: BlendMode.darken,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66090A0D),
                  Color(0x99090A0D),
                  Color(0xF2090A0D),
                ],
                stops: [0, .48, 1],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  color: AppColors.red,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(Icons.fitness_center,
                                    color: AppColors.white, size: 36),
                              ),
                              const SizedBox(height: 48),
                              Text('Tu entrenamiento.\nTu siguiente paso.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge),
                              const SizedBox(height: 14),
                              Text(
                                'Encuentra tu rutina, registra tus visitas y sigue tu progreso con el apoyo de tu entrenador.',
                                style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 16,
                                    height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MusklButton(
                              label: 'Iniciar sesión',
                              icon: Icons.arrow_forward_rounded,
                              onPressed: () => context.push('/login'),
                            ),
                            const SizedBox(height: 12),
                            MusklButton(
                              label: 'Registrarme',
                              style: MusklButtonStyle.secondary,
                              onPressed: () => context.push('/register'),
                            ),
                            const SizedBox(height: 14),
                            Text('Tu gimnasio, contigo.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ));
}

class WorkspacePage extends StatelessWidget {
  const WorkspacePage(
      {super.key,
      required this.title,
      required this.child,
      required this.items,
      required this.selected,
      this.kicker,
      this.header,
      this.onRefresh,
      this.showAppBar = true});
  final String title;
  final Widget child;
  final List<(String, IconData, String)> items;
  final int selected;
  final String? kicker;
  final Widget? header;
  final bool showAppBar;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: showAppBar
            ? AppBar(
                toolbarHeight: header == null
                    ? null
                    : 96 * MediaQuery.textScalerOf(context).scale(1),
                title: header ??
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (kicker != null)
                          Text(kicker!,
                              style: TextStyle(
                                  color: AppColors.textAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2)),
                        Text(title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900)),
                      ],
                    ),
                actions: [
                    if (authController.session?.role == UserRole.admin)
                      IconButton(
                          tooltip: 'Solicitudes pendientes',
                          onPressed: () {
                            final route =
                                switch (authController.session?.role) {
                              UserRole.client => '/home/phase-available',
                              UserRole.trainer => '/trainer',
                              UserRole.admin => '/admin/requests',
                              null => '/',
                            };
                            context.push(route);
                          },
                          icon: const Icon(Icons.notifications_none)),
                  ])
            : null,
        body: SafeArea(
            child: onRefresh == null
                ? _content()
                : RefreshIndicator(onRefresh: onRefresh!, child: _content())),
        bottomNavigationBar: MusklBottomNav(
          items: items.map((e) => MusklNavItem(e.$1, e.$2)).toList(),
          currentIndex: selected,
          onTap: (i) {
            final destination = items[i].$3;
            if (GoRouterState.of(context).uri.path == destination) return;
            context.push(destination);
          },
        ),
      );

  Widget _content() => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: SizedBox(width: double.infinity, child: child)))
        ],
      );
}

String _notificationsPath(UserRole? role) => switch (role) {
      UserRole.client => '/home/notifications',
      UserRole.trainer => '/trainer/notifications',
      UserRole.admin => '/admin/notifications',
      null => '/welcome',
    };

String _accessibilityPath(UserRole? role) => switch (role) {
      UserRole.client => '/home/accessibility',
      UserRole.trainer => '/trainer/accessibility',
      UserRole.admin => '/admin/accessibility',
      null => '/welcome',
    };

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final UserRole? _role = authController.session?.role;
  Map<String, dynamic> _profile = {};
  Map<String, dynamic> _adminPreferences = {};
  Map<String, bool> _clientPreferences = {
    'routine_updates': true,
    'account_updates': true,
  };
  bool _pushNotificationsEnabled = false;
  bool _loading = true;
  bool _saving = false;
  late Future<List<Map<String, dynamic>>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _loadNotifications();
    _load();
  }

  Future<List<Map<String, dynamic>>> _loadNotifications() => switch (_role) {
        UserRole.client => authController.clientNotifications(),
        UserRole.trainer => authController.trainerNotifications(),
        UserRole.admin => authController.adminNotifications(),
        null => Future.value(const <Map<String, dynamic>>[]),
      };

  Future<void> _openNotification(Map<String, dynamic> notification) async {
    final payload = notification['payload'] is Map
        ? Map<String, dynamic>.from(notification['payload'] as Map)
        : <String, dynamic>{};
    if (notification['kind'] == 'gym_announcement' &&
        payload['announcement_id'] != null) {
      final path = switch (_role) {
        UserRole.client => '/home/announcements',
        UserRole.trainer => '/trainer/announcements',
        _ => null,
      };
      if (path != null) {
        await context.push(Uri(path: path, queryParameters: {
          'id': payload['announcement_id'].toString(),
          'notification_id': notification['id'].toString(),
        }).toString());
      }
    } else if (_role == UserRole.client &&
        notification['kind'] == 'new_phase_available') {
      context.push('/home/phase-available');
    } else if (_role == UserRole.admin &&
        notification['kind'] == 'account_deletion_requested') {
      context.push('/admin/requests');
    } else if (_role == UserRole.trainer &&
        notification['kind'] == 'client_activity' &&
        payload['client_id'] != null) {
      context.push(Uri(path: '/trainer/client', queryParameters: {
        'id': payload['client_id'].toString(),
        'name': notification['body'].toString().split(' completó').first,
      }).toString());
    }
  }

  Future<void> _confirmNotificationRead(
      Map<String, dynamic> notification) async {
    final id = notification['id'].toString();
    try {
      switch (_role) {
        case UserRole.client:
          await authController.markClientNotificationRead(notificationId: id);
        case UserRole.trainer:
          await authController.markTrainerNotificationRead(notificationId: id);
        case UserRole.admin:
          await authController.markAdminNotificationRead(notificationId: id);
        case null:
          return;
      }
      if (!mounted) return;
      setState(() => _notifications = _loadNotifications());
    } catch (error) {
      _showMessage('No se pudo quitar la notificación: $error');
    }
  }

  Future<void> _load() async {
    try {
      _pushNotificationsEnabled =
          await pushNotificationService.getPushNotificationsEnabled();
      if (_role == UserRole.client) {
        final values = await Future.wait([
          authController.clientDashboard(),
          authController.clientNotificationPreferences(),
        ]);
        _profile = values[0];
        _clientPreferences = Map<String, bool>.from(values[1]
            .map((key, value) => MapEntry(key.toString(), value == true)));
      } else if (_role == UserRole.trainer) {
        _profile = await authController.trainerProfile();
      } else if (_role == UserRole.admin) {
        final values = await Future.wait([
          authController.ownProfile(),
          authController.adminPreferences(),
        ]);
        _profile = values[0];
        _adminPreferences = values[1];
      }
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (mounted) setState(() => _loading = false);
      _showMessage('No se pudieron cargar las preferencias: $error');
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _readablePushError(Object error) => error is AuthException
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');

  bool get _pushEnabled => _pushNotificationsEnabled;

  Future<void> _setPush(bool enabled) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (_role == UserRole.client) {
        if (enabled) {
          await pushNotificationService.enablePushNotifications();
        } else {
          await pushNotificationService.disablePushNotifications();
        }
      } else {
        if (enabled) {
          await pushNotificationService.enablePushNotifications();
        } else {
          await pushNotificationService.disablePushNotifications();
        }
        _profile['push_notifications_enabled'] = enabled;
      }
      _pushNotificationsEnabled = enabled;
      if (mounted) setState(() {});
    } catch (error) {
      _showMessage(
          'No se pudieron cambiar las notificaciones: ${_readablePushError(error)}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setClientReminder(bool enabled) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (enabled) {
        await pushNotificationService.enableClientReminders();
      } else {
        await pushNotificationService.disableClientReminders();
      }
      _profile['push_reminders_enabled'] = enabled;
      if (mounted) setState(() {});
    } catch (error) {
      _showMessage('No se pudo guardar el recordatorio: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setClientPreference(String key, bool enabled) async {
    if (_saving) return;
    final previous = Map<String, bool>.from(_clientPreferences);
    final updated = {...previous, key: enabled};
    setState(() {
      _saving = true;
      _clientPreferences = updated;
    });
    try {
      final saved = await authController.updateClientNotificationPreferences(
        routineUpdates: updated['routine_updates'] ?? true,
        accountUpdates: updated['account_updates'] ?? true,
      );
      if (mounted) {
        setState(() => _clientPreferences = Map<String, bool>.from(saved
            .map((key, value) => MapEntry(key.toString(), value == true))));
      }
    } catch (error) {
      _showMessage('No se guardó la preferencia: $error');
      if (mounted) setState(() => _clientPreferences = previous);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Map<String, bool> get _trainerPreferences => Map<String, bool>.from(
      _profile['notification_preferences'] as Map? ?? const {});

  Future<void> _setTrainerPreference(String key, bool value) async {
    if (_saving) return;
    final previous = _trainerPreferences;
    final updated = {..._trainerPreferences, key: value};
    setState(() {
      _saving = true;
      _profile['notification_preferences'] = updated;
    });
    try {
      final saved = await authController.updateTrainerProfile(
        firstName: (_profile['first_name'] ?? '').toString(),
        lastName: (_profile['last_name'] ?? '').toString(),
        email: (_profile['email'] ?? '').toString(),
        phone: (_profile['phone'] ?? '').toString(),
        specialty: (_profile['specialty'] ?? '').toString(),
        bio: (_profile['bio'] ?? '').toString(),
        notificationPreferences: updated,
      );
      if (mounted) setState(() => _profile = saved);
    } catch (error) {
      _showMessage('No se guardó la preferencia: $error');
      if (mounted) {
        setState(() => _profile['notification_preferences'] = previous);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setAdminPreference(String key, bool enabled) async {
    if (_saving) return;
    final updated = {..._adminPreferences, key: enabled};
    setState(() => _saving = true);
    try {
      final saved = await authController.updateAdminPreferences(
        newRequests: updated['new_requests'] != false,
        accountDeletions: updated['account_deletions'] != false,
      );
      if (mounted) setState(() => _adminPreferences = saved);
    } catch (error) {
      _showMessage('No se guardó la preferencia: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _switch(String title, String description, bool value,
          ValueChanged<bool>? onChanged, IconData icon) =>
      MusklCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(description,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: value,
              activeThumbColor: AppColors.red,
              onChanged: _saving ? null : onChanged,
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final nav = switch (_role) {
      UserRole.client => _clientNav,
      UserRole.trainer => _trainerNav,
      UserRole.admin => _adminNav,
      null => _clientNav,
    };
    final selected = _role == UserRole.client ? 3 : 4;
    return WorkspacePage(
      title: 'Notificaciones',
      kicker: 'PREFERENCIAS',
      items: nav,
      selected: selected,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_saving) const LinearProgressIndicator(),
              const Text(
                  'Consulta tus avisos y elige cuáles recibir en este teléfono.'),
              _section('Avisos recientes'),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _notifications,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return MusklCard(
                      child: Text(
                          'No se pudieron cargar los avisos: ${snapshot.error}'),
                    );
                  }
                  final notices = snapshot.data ?? const [];
                  if (notices.isEmpty) {
                    return const MusklCard(
                      child: Text('No tienes notificaciones nuevas.'),
                    );
                  }
                  return Column(
                    children: [
                      for (final notice in notices)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: MusklCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.notifications_active_outlined,
                                color: AppColors.accent,
                              ),
                              title: Text(notice['title'].toString()),
                              subtitle: Text(notice['body'].toString()),
                              trailing: IconButton(
                                tooltip: 'Quitar notificación',
                                onPressed: _saving
                                    ? null
                                    : () => _confirmNotificationRead(notice),
                                icon: const Icon(Icons.close),
                              ),
                              onTap: () => _openNotification(notice),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              _section('Preferencias de push'),
              const SizedBox(height: 12),
              _switch(
                'Notificaciones en este teléfono',
                'Activa o pausa todos los avisos push de MUSKL.',
                _pushEnabled,
                _setPush,
                Icons.notifications_active_outlined,
              ),
              if (!pushNotificationService.hasFirebaseConfiguration) ...[
                const SizedBox(height: 8),
                MusklCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: AppColors.accent),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Esta APK se compiló sin la configuración de Firebase. No podrá registrar este teléfono ni recibir notificaciones push. Instala la APK generada por el flujo de Android en GitHub Actions.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_role == UserRole.client) ...[
                const SizedBox(height: 8),
                _switch(
                  'Recordatorio de rutina y racha',
                  'Aviso nocturno cuando tengas entrenamiento pendiente.',
                  _profile['push_reminders_enabled'] == true,
                  _setClientReminder,
                  Icons.local_fire_department_outlined,
                ),
                const SizedBox(height: 8),
                _switch(
                  'Cambios de rutina o entrenador',
                  'Cuando te asignen una rutina o publiquen una fase.',
                  _clientPreferences['routine_updates'] ?? true,
                  (value) => _setClientPreference('routine_updates', value),
                  Icons.fitness_center,
                ),
                const SizedBox(height: 8),
                _switch(
                  'Avisos de mi cuenta',
                  'Confirmaciones de cambios importantes de tu perfil.',
                  _clientPreferences['account_updates'] ?? true,
                  (value) => _setClientPreference('account_updates', value),
                  Icons.person_outline,
                ),
              ],
              if (_role == UserRole.trainer) ...[
                const SizedBox(height: 8),
                _switch(
                    'Actividad de clientes',
                    'Aviso cuando un socio termina una rutina.',
                    _trainerPreferences['client_activity'] ?? true,
                    (value) => _setTrainerPreference('client_activity', value),
                    Icons.fitness_center),
                const SizedBox(height: 8),
                _switch(
                    'Rutinas por vencer',
                    'Recordatorios sobre fases próximas a vencer.',
                    _trainerPreferences['routine_expiry'] ?? true,
                    (value) => _setTrainerPreference('routine_expiry', value),
                    Icons.event_repeat_outlined),
                const SizedBox(height: 8),
                _switch(
                    'Recordatorio diario',
                    'Resumen diario de actividad de tus clientes.',
                    _trainerPreferences['daily_reminder'] ?? false,
                    (value) => _setTrainerPreference('daily_reminder', value),
                    Icons.alarm_outlined),
              ],
              if (_role == UserRole.admin) ...[
                const SizedBox(height: 8),
                _switch(
                    'Nuevas solicitudes',
                    'Aviso cuando haya solicitudes de cuentas por revisar.',
                    _adminPreferences['new_requests'] != false,
                    (value) => _setAdminPreference('new_requests', value),
                    Icons.person_add_alt_outlined),
                const SizedBox(height: 8),
                _switch(
                    'Solicitudes de eliminación',
                    'Aviso cuando un socio solicite dar de baja su cuenta.',
                    _adminPreferences['account_deletions'] != false,
                    (value) => _setAdminPreference('account_deletions', value),
                    Icons.person_off_outlined),
              ],
            ]),
    );
  }
}

class GymAnnouncementsBoardScreen extends StatefulWidget {
  const GymAnnouncementsBoardScreen({
    super.key,
    this.initialAnnouncementId,
    this.notificationId,
  });

  final String? initialAnnouncementId;
  final String? notificationId;

  @override
  State<GymAnnouncementsBoardScreen> createState() =>
      _GymAnnouncementsBoardScreenState();
}

class _GymAnnouncementsBoardScreenState
    extends State<GymAnnouncementsBoardScreen> {
  late Future<List<Map<String, dynamic>>> _announcements;
  late final UserRole? _role = authController.session?.role;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialAnnouncementId;
    _announcements = authController.currentGymAnnouncements();
    unawaited(_markNotificationRead());
  }

  Future<void> _markNotificationRead() async {
    final id = widget.notificationId;
    if (id == null || id.isEmpty) return;
    try {
      switch (_role) {
        case UserRole.client:
          await authController.markClientNotificationRead(notificationId: id);
        case UserRole.trainer:
          await authController.markTrainerNotificationRead(notificationId: id);
        default:
          return;
      }
    } catch (_) {
      // The announcement board remains available if inbox acknowledgement fails.
    }
  }

  String _dateLabel(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return 'Vigente';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return 'Hasta $day/$month · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isClient = _role == UserRole.client;
    return WorkspacePage(
      title: 'Avisos',
      kicker: 'DEL GIMNASIO',
      items: isClient ? _clientNav : _trainerNav,
      selected: isClient ? 3 : 4,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _announcements,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return MusklCard(
              child:
                  Text('No se pudieron cargar los avisos: ${snapshot.error}'),
            );
          }
          final notices = snapshot.data ?? const [];
          Map<String, dynamic>? selected;
          for (final notice in notices) {
            if (notice['id']?.toString() == _selectedId) {
              selected = notice;
              break;
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                  'Los avisos publicados por el gimnasio aparecen aquí hasta su fecha de vencimiento.'),
              if (selected != null) ...[
                _section('Aviso completo'),
                MusklCard(
                  selected: true,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.campaign_rounded,
                                color: AppColors.textAccent, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selected['title']?.toString() ??
                                    'Aviso del gimnasio',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                          ]),
                      const SizedBox(height: 12),
                      Text(selected['body']?.toString() ?? '',
                          style: const TextStyle(height: 1.45)),
                      const SizedBox(height: 12),
                      Text(_dateLabel(selected['expires_at']),
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
              _section('Tablero de avisos',
                  action: selected == null ? null : 'Cerrar detalle',
                  onAction: selected == null
                      ? null
                      : () => setState(() => _selectedId = null)),
              if (notices.isEmpty)
                const MusklCard(
                  child: Text('No hay avisos vigentes por ahora.'),
                ),
              for (final notice in notices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () =>
                        setState(() => _selectedId = notice['id']?.toString()),
                    child: MusklCard(
                      child: Row(
                        children: [
                          Icon(Icons.campaign_outlined,
                              color: AppColors.textAccent),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(notice['title']?.toString() ?? 'Aviso',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(notice['body']?.toString() ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(_dateLabel(notice['expires_at']),
                                    style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 10)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class AccessibilitySettingsScreen extends StatelessWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = authController.session?.role;
    final nav = switch (role) {
      UserRole.client => _clientNav,
      UserRole.trainer => _trainerNav,
      UserRole.admin => _adminNav,
      null => _clientNav,
    };
    return WorkspacePage(
      title: 'Apariencia y texto',
      kicker: 'PERSONALIZA MUSKL',
      items: nav,
      selected: switch (role) {
        UserRole.client => 3,
        UserRole.trainer || UserRole.admin => 4,
        null => 0,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section('Tema de la app'),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: appThemeModeNotifier,
            builder: (context, mode, _) => MusklCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Elige cómo quieres ver MUSKL.'),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: _appearanceChoice(
                        label: 'Oscura',
                        icon: Icons.dark_mode_outlined,
                        selected: mode == ThemeMode.dark,
                        onTap: () => _setThemeMode(ThemeMode.dark),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _appearanceChoice(
                        label: 'Clara',
                        icon: Icons.light_mode_outlined,
                        selected: mode == ThemeMode.light,
                        onTap: () => _setThemeMode(ThemeMode.light),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
          _section('Tamaño del texto'),
          ValueListenableBuilder<double>(
            valueListenable: appTextScaleNotifier,
            builder: (context, scale, _) => MusklCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Elige el tamaño que te resulte más cómodo.'),
                  const SizedBox(height: 10),
                  Row(children: [
                    for (final (index, option) in const [
                      (0.7, 'Pequeña'),
                      (1.0, 'Normal'),
                      (1.1, 'Grande'),
                    ].indexed) ...[
                      if (index > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _appearanceChoice(
                          label: option.$2,
                          selected: (scale - option.$1).abs() < 0.01,
                          onTap: () => _setTextScale(option.$1),
                        ),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 10),
                  Text(
                    'Vista previa del texto',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _setThemeMode(ThemeMode mode) {
  appThemeModeNotifier.value = mode;
  unawaited(appPreferencesStorage.write(
    key: 'app_theme_mode',
    value: mode == ThemeMode.light ? 'light' : 'dark',
  ));
}

void _setTextScale(double scale) {
  appTextScaleNotifier.value = scale;
  unawaited(appPreferencesStorage.write(
    key: 'app_text_scale',
    value: scale.toString(),
  ));
}

Widget _appearanceChoice({
  required String label,
  IconData? icon,
  required bool selected,
  required VoidCallback onTap,
}) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: Duration.zero,
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.red.withValues(alpha: .14)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.red : AppColors.surfaceHigh,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 17,
                  color: selected ? AppColors.red : AppColors.textMuted),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? AppColors.red : AppColors.textMuted,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

const _clientNav = [
  ('Inicio', Icons.home_outlined, '/home'),
  ('Rutina', Icons.fitness_center, '/home/routine'),
  ('Asistencia', Icons.calendar_month_outlined, '/home/attendance'),
  ('Perfil', Icons.person_outline, '/home/profile'),
];
const _trainerNav = [
  ('Clientes', Icons.people_outline, '/trainer'),
  ('Rutinas', Icons.fitness_center, '/trainer/routines'),
  ('Crear', Icons.add_circle_outline, '/trainer/routine/new'),
  ('Solicitudes', Icons.person_add_alt_1_outlined, '/trainer/requests'),
  ('Ajustes', Icons.settings_outlined, '/trainer/settings'),
];
const _adminNav = [
  ('Panel', Icons.dashboard_outlined, '/admin'),
  ('Usuarios', Icons.people_outline, '/admin/users'),
  ('Rutinas', Icons.fitness_center, '/admin/routines'),
  ('Avisos', Icons.campaign_outlined, '/admin/announcements'),
  ('Ajustes', Icons.settings_outlined, '/admin/settings'),
];

Widget _section(String title, {String? action, VoidCallback? onAction}) =>
    Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0))),
        if (action != null)
          TextButton(
              onPressed: onAction,
              child:
                  Text(action, style: TextStyle(color: AppColors.textAccent)))
      ]),
    );

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend(
      {required this.color, required this.label, required this.filled});

  final Color color;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? color : Colors.transparent,
              border: filled ? null : Border.all(color: color),
            ),
          ),
          SizedBox(width: 6),
          Text(label, style: TextStyle(color: AppColors.textMuted)),
        ],
      );
}

Widget _metric(String value, String label, {Color? color, Color? background}) {
  final foreground = color ?? AppColors.white;
  final fill = background ?? AppColors.surface;
  final labelColor =
      fill.computeLuminance() > .42 ? const Color(0xFF191B21) : Colors.white;
  return Expanded(
    child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.surfaceHigh)),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: foreground)),
          const SizedBox(height: 4),
          Text(label.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: labelColor, fontWeight: FontWeight.w700, fontSize: 11))
        ])),
  );
}

String _restTimeLabel(Object? value) {
  final seconds = int.tryParse(value?.toString() ?? '') ?? 0;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

String _membershipExpiryText(Object? value) {
  final expiry = DateTime.tryParse(value?.toString() ?? '');
  if (expiry == null) return 'Vencimiento sin registrar';
  final date = DateTime(expiry.year, expiry.month, expiry.day);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final daysLeft = date.difference(today).inDays;
  final formatted =
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  if (daysLeft < 0) return 'Venció el $formatted';
  if (daysLeft == 0) return 'Vence hoy · $formatted';
  return 'Vence el $formatted · faltan $daysLeft días';
}

String _profileDateLabel(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return 'Sin fecha';
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

Widget _record(String title, String subtitle,
        {IconData icon = Icons.fitness_center,
        String? badge,
        bool editable = false,
        VoidCallback? onTap}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: MusklCard(
              child: Row(children: [
            CircleAvatar(
                backgroundColor: AppColors.bg,
                child: Icon(icon, color: AppColors.red, size: 20)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 13))
                ])),
            if (badge != null)
              Text(badge,
                  style: TextStyle(
                      color: AppColors.accent, fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            Icon(editable ? Icons.edit_outlined : Icons.chevron_right,
                color: AppColors.textMuted),
          ]))),
    );

Widget _profileInfoField(String label, String value,
        {required IconData icon, VoidCallback? onEdit, bool enabled = true}) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label.toUpperCase(),
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .9)),
            const SizedBox(height: 4),
            Text(value.trim().isEmpty ? 'Sin información' : value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Editar $label',
            onPressed: enabled ? onEdit : null,
            icon: const Icon(Icons.edit_outlined),
          ),
      ]),
    );

Future<void> _openGymWhatsApp(BuildContext context, String phone) async {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return;
  final internationalNumber = digits.startsWith('52') ? digits : '52$digits';
  final uri = Uri.https('wa.me', '/$internationalNumber');
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo abrir WhatsApp en este dispositivo.'),
      ));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo abrir WhatsApp en este dispositivo.'),
      ));
    }
  }
}

Widget _profileBioInline(String value) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.notes_outlined, color: AppColors.accent, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text('BIOGRAFÍA',
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: .8,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMuted)),
            ),
          ]),
          const SizedBox(height: 2),
          Text(
            value.trim().isEmpty
                ? 'Agrega una descripción para que los demás te conozcan mejor.'
                : value.trim(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            style: TextStyle(
              color:
                  value.trim().isEmpty ? AppColors.textMuted : AppColors.white,
              height: 1.3,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );

Widget _compactProfileMeta(String label, String value, IconData icon) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceHigh),
      ),
      child: Row(children: [
        Icon(icon, color: AppColors.accent, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5)),
              const SizedBox(height: 3),
              Text(value.isEmpty ? 'Sin información' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ]),
    );

Widget _exerciseThumbnail(Map<String, dynamic> exercise,
        {required double height}) =>
    ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: (exercise['media_url'] ?? '').toString().isEmpty
            ? Container(
                color: AppColors.surfaceHigh.withValues(alpha: .4),
                alignment: Alignment.center,
                child: Icon(Icons.fitness_center,
                    color: AppColors.textMuted, size: 30),
              )
            : (exercise['media_mime'] ?? '').toString().startsWith('video/')
                ? _StaticVideoThumbnail(
                    key: ValueKey(exercise['media_url']),
                    url: exercise['media_url'].toString(),
                  )
                : Container(
                    color: AppColors.surfaceHigh.withValues(alpha: .25),
                    alignment: Alignment.center,
                    child: Image.network(
                      exercise['media_url'].toString(),
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    value: progress.expectedTotalBytes == null
                                        ? null
                                        : progress.cumulativeBytesLoaded /
                                            progress.expectedTotalBytes!,
                                  ),
                                ),
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                        size: 30,
                      ),
                    ),
                  ),
      ),
    );

class _StaticVideoThumbnail extends StatefulWidget {
  const _StaticVideoThumbnail({super.key, required this.url});

  final String url;

  @override
  State<_StaticVideoThumbnail> createState() => _StaticVideoThumbnailState();
}

class _StaticVideoThumbnailState extends State<_StaticVideoThumbnail> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller.initialize().then((_) async {
      await _controller.setVolume(0);
      await _controller.seekTo(Duration.zero);
      await _controller.pause();
      if (mounted) setState(() => _ready = true);
    }).catchError((Object _) {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _failed || !_controller.value.isInitialized) {
      return Container(
        color: AppColors.bg,
        alignment: Alignment.center,
        child: Icon(
          _failed ? Icons.broken_image_outlined : Icons.movie_outlined,
          color: _failed ? AppColors.textMuted : AppColors.red,
          size: 22,
        ),
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      final aspectRatio = _controller.value.aspectRatio;
      if (aspectRatio <= 0 || constraints.maxHeight <= 0) {
        return const SizedBox.shrink();
      }
      final width = aspectRatio >= constraints.maxWidth / constraints.maxHeight
          ? constraints.maxWidth
          : constraints.maxHeight * aspectRatio;
      return Container(
        color: AppColors.bg,
        alignment: Alignment.center,
        child: SizedBox(
          width: width,
          height: width / aspectRatio,
          child: VideoPlayer(_controller),
        ),
      );
    });
  }
}

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});
  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  late Future<Map<String, dynamic>> _dashboard;

  Future<void> _dismissAnnouncement(String notificationId) async {
    try {
      await authController.markClientNotificationRead(
          notificationId: notificationId);
      if (mounted) {
        setState(() => _dashboard = authController.clientDashboard());
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo quitar el aviso: $error')));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _dashboard = authController.clientDashboard();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
      future: _dashboard,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is AuthException
              ? error.message
              : error?.toString() ?? 'Error desconocido.';
          return Scaffold(
              body: Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_outlined,
                              size: 42, color: AppColors.red),
                          const SizedBox(height: 12),
                          const Text('No se pudo cargar tu información',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(message,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textAccent)),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => setState(() =>
                                _dashboard = authController.clientDashboard()),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ))));
        }
        final data = snapshot.data ?? {};
        return WorkspacePage(
          title: 'Inicio',
          items: _clientNav,
          selected: 0,
          onRefresh: () async {
            final next = authController.clientDashboard();
            setState(() => _dashboard = next);
            await next;
          },
          child: ClientHomeContent(
            data: data,
            onNavigate: (route) => context.push(route),
            onDismissAnnouncement: (id) => unawaited(_dismissAnnouncement(id)),
          ),
        );
      });
}

class ClientTrainerSelectionScreen extends StatefulWidget {
  const ClientTrainerSelectionScreen({super.key});

  @override
  State<ClientTrainerSelectionScreen> createState() =>
      _ClientTrainerSelectionScreenState();
}

class _ClientTrainerSelectionScreenState
    extends State<ClientTrainerSelectionScreen> {
  late Future<Map<String, dynamic>> _data;
  String? _sendingId;

  @override
  void initState() {
    super.initState();
    _data = authController.clientTrainers();
  }

  Future<void> _request(String trainerId) async {
    setState(() => _sendingId = trainerId);
    try {
      await authController.requestClientTrainer(trainerId: trainerId);
      if (!mounted) return;
      setState(() => _data = authController.clientTrainers());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Solicitud enviada. Espera a que el entrenador la acepte.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo enviar la solicitud: $error')));
      }
    } finally {
      if (mounted) setState(() => _sendingId = null);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
        title: 'Elegir entrenador',
        kicker: 'SOCIO',
        items: _clientNav,
        selected: 3,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _data,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text(
                  'No se pudieron cargar los entrenadores: ${snapshot.error}');
            }
            final data = snapshot.data ?? {};
            final assignedId = data['assigned_trainer_id']?.toString();
            final pending = data['pending_request'] as Map?;
            final pendingId = pending?['trainer_id']?.toString();
            final trainers = (data['trainers'] as List? ?? [])
                .map((row) => Map<String, dynamic>.from(row as Map))
                .toList();
            if (assignedId != null) {
              return MusklCard(
                  child: Text(
                      'Ya tienes entrenador asignado: ${data['assigned_trainer_name'] ?? ''}. Tu entrenador podrá asignarte una rutina.'));
            }
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                      'Elige a quién quieres solicitar. La asignación se confirma cuando el entrenador acepte.'),
                  if (pendingId != null) ...[
                    const SizedBox(height: 12),
                    MusklCard(
                        child: Text(
                            'Solicitud pendiente para ${pending?['trainer_name'] ?? 'el entrenador seleccionado'}. Puedes elegir otro entrenador si lo prefieres.')),
                  ],
                  const SizedBox(height: 12),
                  if (trainers.isEmpty)
                    const MusklCard(
                        child: Text(
                            'Todavía no hay entrenadores disponibles. Puedes volver a intentarlo después.')),
                  for (final trainer in trainers)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MusklCard(
                        child: Row(children: [
                          const Icon(Icons.fitness_center,
                              color: AppColors.red),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(
                                    '${trainer['first_name']} ${trainer['last_name']}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                if ((trainer['specialty'] ?? '')
                                    .toString()
                                    .isNotEmpty)
                                  Text(trainer['specialty'].toString(),
                                      style: TextStyle(
                                          color: AppColors.textMuted)),
                              ])),
                          FilledButton(
                            onPressed: _sendingId != null
                                ? null
                                : () => _request(trainer['id'].toString()),
                            child: Text(_sendingId == trainer['id'].toString()
                                ? 'Enviando…'
                                : pendingId == trainer['id'].toString()
                                    ? 'Elegido'
                                    : 'Solicitar'),
                          ),
                        ]),
                      ),
                    ),
                ]);
          },
        ),
      );
}

class ClientRoutineScreen extends StatefulWidget {
  const ClientRoutineScreen({super.key});
  @override
  State<ClientRoutineScreen> createState() => _ClientRoutineScreenState();
}

class _ClientRoutineScreenState extends State<ClientRoutineScreen>
    with WidgetsBindingObserver {
  late int _day;
  late Future<Map<String, dynamic>> _routine;
  Set<int> _openGymDays = {1, 2, 3, 4, 5, 6, 7};
  bool _gymScheduleLoading = true;
  String? _historyPhaseId;
  final Stopwatch _workoutClock = Stopwatch();
  final FlutterTts _speech = FlutterTts();
  final Set<String> _completedExerciseIds = {};
  Timer? _ticker;
  int _nextEncouragementSeconds = 5 * 60;
  int _encouragementIndex = 0;
  bool _isForeground = true;
  bool _workoutFinished = false;
  bool _saving = false;
  bool _encouragementVisible = false;
  String _activeEncouragement = '';

  static const _encouragements = [
    '¡Bien hecho! Mantén ese ritmo, vas muy bien.',
    'Cada repetición cuenta. ¡Sigue así!',
    '¡Buen trabajo! Estás más cerca de tu meta.',
    'Tu esfuerzo se nota. ¡Tú puedes!',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _day = DateTime.now().weekday;
    _workoutClock.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _configureSpeech();
    _load();
    _loadGymSchedule();
  }

  Future<void> _loadGymSchedule() async {
    try {
      final dashboard = await authController.clientDashboard();
      if (!mounted) return;
      final openDays = _openGymWeekdays(dashboard['gym_opening_hours']);
      setState(() {
        _openGymDays = openDays;
        _gymScheduleLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _gymScheduleLoading = false);
    }
  }

  String _unavailableDayMessage(Map<String, dynamic> data) {
    switch (data['day_status']?.toString()) {
      case 'completed':
        return '¡Ya completaste la rutina de este día! Puedes consultar los ejercicios en el Historial.';
      case 'session_recorded':
        return 'La sesión de este día ya quedó registrada.';
      case 'rescheduled':
        return 'La sesión quedó pendiente y se recorrió para el siguiente día disponible.';
      case 'queued':
        return 'Esta sesión se habilitará después de completar la rutina pendiente anterior.';
      case 'not_assigned':
        return 'Esta rutina todavía no estaba asignada cuando llegó este día.';
      case 'rest':
        return 'Este es un día de descanso; no tiene ejercicios programados.';
      case 'missed':
        return 'Este día ya pasó. La sesión pendiente ya no está disponible esta semana.';
      case 'closed':
        return 'El gimnasio permanece cerrado este día; no hay rutina ni asistencia programada.';
      default:
        return data['day_unavailable_reason'] == 'closed'
            ? 'El gimnasio permanece cerrado este día; no hay rutina ni asistencia programada.'
            : 'Este día ya pasó. Los ejercicios no están disponibles para abrir.';
    }
  }

  Future<void> _configureSpeech() async {
    try {
      await _speech.setLanguage('es-MX');
      await _speech.setSpeechRate(0.48);
      await _speech.setVolume(0.9);
    } catch (_) {
      // The visual encouragement still works if device speech is unavailable.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground && !_workoutFinished) {
      _workoutClock.start();
      if (mounted) setState(_load);
    } else {
      _workoutClock.stop();
      _stopEncouragementSpeech();
    }
  }

  void _tick() {
    if (!_isForeground || _workoutFinished) return;
    final elapsed = _workoutClock.elapsed.inSeconds;
    if (elapsed >= _nextEncouragementSeconds) {
      _nextEncouragementSeconds += 5 * 60;
      _showEncouragement();
    }
  }

  void _showEncouragement() {
    final message =
        _encouragements[_encouragementIndex % _encouragements.length];
    _encouragementIndex++;
    HapticFeedback.mediumImpact();
    if (mounted) {
      setState(() {
        _activeEncouragement = message;
        _encouragementVisible = true;
      });
      Future<void>.delayed(const Duration(seconds: 5), () {
        if (mounted && _activeEncouragement == message) {
          setState(() => _encouragementVisible = false);
        }
      });
    }
    _playEncouragement(message);
  }

  Future<void> _playEncouragement(String message) async {
    try {
      if (_isForeground) await _speech.speak(message);
    } catch (_) {
      // Speech is optional; never interrupt the exercise flow.
    }
  }

  Future<void> _stopEncouragementSpeech() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  void _load() {
    final phaseId = _historyPhaseId;
    _routine = phaseId == null
        ? authController.clientRoutine(day: _day)
        : authController.clientHistoricalRoutine(phaseId: phaseId, day: _day);
  }

  Future<void> _openRoutineHistory() async {
    try {
      final history = await authController.clientRoutineHistory();
      if (!mounted) return;
      if (history.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Todavía no hay rutinas o fases anteriores en tu historial.'),
        ));
        return;
      }
      final selected = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: .65,
            minChildSize: .35,
            maxChildSize: .9,
            builder: (context, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                const ListTile(
                  leading: Icon(Icons.history, color: AppColors.red),
                  title: Text('Rutinas y fases anteriores'),
                  subtitle: Text(
                      'Consulta los ejercicios sin modificar tu progreso actual.'),
                ),
                for (final item in history)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.surfaceHigh,
                      child: Icon(
                        item['earlier_phase_of_current_routine'] == true
                            ? Icons.layers_outlined
                            : Icons.fitness_center,
                        color: AppColors.accent,
                      ),
                    ),
                    title: Text(item['routine_name'].toString()),
                    subtitle: Text(
                      '${item['phase_name']} · Fase ${item['phase_number']} · '
                      '${item['completed_workouts'] ?? 0} sesiones registradas'
                      '${item['last_workout_date'] == null ? '' : ' · Última: ${item['last_workout_date']}'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pop(sheetContext, item),
                  ),
              ],
            ),
          ),
        ),
      );
      if (selected == null || !mounted) return;
      setState(() {
        _historyPhaseId = selected['phase_id'].toString();
        _completedExerciseIds.clear();
        _load();
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('No se pudo cargar el historial: $error'),
        ));
      }
    }
  }

  void _showCurrentRoutine() {
    setState(() {
      _historyPhaseId = null;
      _completedExerciseIds.clear();
      _load();
    });
  }

  Future<void> _complete() async {
    if (!mounted) return;
    final data = await _routine;
    final total = (data['exercises'] as List? ?? []).length;
    final done = ((data['completed_exercise_ids'] as List? ?? [])
            .map((id) => id.toString())
            .toSet()
          ..addAll(_completedExerciseIds))
        .length;
    if (done < total) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Finalizar esta sesión?'),
          content: Text(
              'Llevas $done de $total ejercicios. La sesión se cerrará y se registrará tu visita de hoy al gimnasio.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Seguir entrenando')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Finalizar')),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    setState(() => _saving = true);
    try {
      final durationSeconds =
          _workoutClock.elapsed.inSeconds.clamp(1, 86400).toInt();
      final dayNumber =
          int.tryParse((data['scheduled_day_number'] ?? _day).toString()) ??
              _day;
      final completion = await authController.completeClientWorkout(
          durationSeconds: durationSeconds, dayNumber: dayNumber);
      _workoutFinished = true;
      _workoutClock.stop();
      await _stopEncouragementSpeech();
      if (mounted) {
        context.push(Uri(path: '/home/complete', queryParameters: {
          'exercise_count': completion['exercise_count'].toString(),
          'sessions_this_week':
              completion['sessions_this_week']?.toString() ?? '1',
          'sessions_total': completion['sessions_total']?.toString() ?? '1',
          'fully_completed':
              completion['fully_completed'] == true ? 'true' : 'false',
          'scheduled_exercise_count':
              completion['scheduled_exercise_count']?.toString() ??
                  total.toString(),
          if (completion['duration_seconds'] != null)
            'duration_seconds': completion['duration_seconds'].toString(),
          'date': completion['date']?.toString() ?? '',
        }).toString());
      }
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo completar la rutina: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _stopEncouragementSpeech();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Mi rutina',
      header: FutureBuilder<Map<String, dynamic>>(
        future: _routine,
        builder: (context, snapshot) {
          final data = snapshot.data;
          final assigned = snapshot.connectionState == ConnectionState.done &&
              !snapshot.hasError &&
              data?['assigned'] == true;
          final name =
              assigned ? (data?['routine_name'] ?? '').toString().trim() : '';
          final details = assigned
              ? [data?['phase_name'], data?['goal']]
                  .where((value) =>
                      value != null && value.toString().trim().isNotEmpty)
                  .map((value) => value.toString().trim())
                  .join(' · ')
              : '';
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  data?['historical'] == true
                      ? 'HISTORIAL · SOLO CONSULTA'
                      : assigned
                          ? 'PLAN DE ENTRENAMIENTO'
                          : 'MI ENTRENAMIENTO',
                  style: TextStyle(
                      color: AppColors.textAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3)),
              const SizedBox(height: 3),
              Text(
                assigned
                    ? name.isEmpty
                        ? 'Rutina asignada'
                        : name
                    : 'Mi rutina',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ],
          );
        },
      ),
      items: _clientNav,
      selected: 1,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_gymScheduleLoading) const LinearProgressIndicator(minHeight: 2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final day in const [1, 2, 3, 4, 5, 6, 7]) ...[
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: () => setState(() {
                    _day = day;
                    _load();
                  }),
                  child: MusklCard(
                    selected: _day == day,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                    child: Text(
                      const [
                        'LUN',
                        'MAR',
                        'MIÉ',
                        'JUE',
                        'VIE',
                        'SÁB',
                        'DOM'
                      ][day - 1],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: _gymScheduleLoading || _openGymDays.contains(day)
                            ? AppColors.white
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ]),
        ),
        if (!_gymScheduleLoading && _historyPhaseId == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Los días anteriores siguen visibles para consultar si completaste la sesión o si se recorrió. Solo hoy y los próximos días pueden abrir ejercicios.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _historyPhaseId == null
                      ? '¿Quieres consultar una rutina anterior?'
                      : 'Estás viendo una rutina o fase anterior.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              TextButton.icon(
                onPressed: _openRoutineHistory,
                icon: const Icon(Icons.history, size: 17),
                label: Text(_historyPhaseId == null ? 'Historial' : 'Cambiar'),
              ),
            ],
          ),
        ),
        if (_historyPhaseId != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              onPressed: _showCurrentRoutine,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver a mi rutina actual'),
            ),
          ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: _encouragementVisible
              ? Padding(
                  key: ValueKey(_activeEncouragement),
                  padding: const EdgeInsets.only(top: 8),
                  child: MusklCard(
                    selected: true,
                    child: Row(children: [
                      Icon(Icons.local_fire_department,
                          color: AppColors.accent, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_activeEncouragement,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const Icon(Icons.celebration, color: AppColors.red),
                    ]),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('no-encouragement')),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(_load),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Actualizar rutina'),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<Map<String, dynamic>>(
          future: _routine,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return Text('No se pudo cargar tu rutina: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            final data = snapshot.data ?? {};
            if (data['day_unavailable'] == true) {
              final dayName = _weekDays[_day - 1];
              return MusklCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      data['day_status'] == 'completed'
                          ? Icons.check_circle_outline
                          : data['day_status'] == 'rescheduled'
                              ? Icons.event_repeat_outlined
                              : Icons.info_outline,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$dayName · estado de la sesión',
                              style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 3),
                          Text(_unavailableDayMessage(data),
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            if (data['assigned'] != true)
              return const Column(children: [
                MusklCard(
                    child: Text(
                        'Tu entrenador o el administrador todavía no te han asignado una rutina. Cuando la asignen, aparecerá aquí.')),
              ]);
            final exercises = (data['exercises'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final historical = data['historical'] == true;
            final completedIds = <String>{
              ...((data['completed_exercise_ids'] as List? ?? [])
                  .map((id) => id.toString())),
              ..._completedExerciseIds,
            };
            final completedCount = exercises
                .where((exercise) =>
                    completedIds.contains(exercise['id'].toString()))
                .length;
            final scheduledDate =
                DateTime.tryParse(data['scheduled_for_date']?.toString() ?? '');
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (historical)
                    MusklCard(
                      selected: true,
                      child: Row(
                        children: [
                          Icon(Icons.history, color: AppColors.accent),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Consulta de solo lectura. Esta fase anterior no cambiará tu rutina ni registrará ejercicios.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (data['scheduled_for_date'] != null &&
                      data['today'] != data['scheduled_for_date'])
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                          scheduledDate == null
                              ? 'Hay una sesión pendiente; se recorrió para hoy.'
                              : 'La sesión del ${_weekDays[scheduledDate.weekday - 1]} (${scheduledDate.day}/${scheduledDate.month}) quedó pendiente y se recorrió para hoy.',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ),
                  _section('Ejercicios del día · ${exercises.length}'),
                  if (exercises.isNotEmpty && !historical) ...[
                    Text('Finalizados: $completedCount de ${exercises.length}'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: completedCount / exercises.length,
                      color: AppColors.accent,
                      backgroundColor: AppColors.surfaceHigh,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (exercises.isNotEmpty)
                    LayoutBuilder(builder: (context, constraints) {
                      final tileWidth = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: exercises.asMap().entries.map((entry) {
                          final exercise = entry.value;
                          final exerciseId = exercise['id'].toString();
                          final isCompleted = completedIds.contains(exerciseId);
                          final canCompleteToday =
                              data['can_complete_today'] == true;
                          final canCompleteExercise = canCompleteToday &&
                              data['completed_today'] != true;
                          return SizedBox(
                            width: tileWidth,
                            child: MusklCard(
                              selected: isCompleted,
                              padding: const EdgeInsets.all(9),
                              onTap: historical
                                  ? null
                                  : () async {
                                      if (!canCompleteToday &&
                                          data['completed_today'] != true) {
                                        final routineDay = int.tryParse((exercise[
                                                        'day_number'] ??
                                                    data[
                                                        'scheduled_day_number'] ??
                                                    _day)
                                                .toString()) ??
                                            _day;
                                        final dayLabel =
                                            routineDay >= 1 && routineDay <= 7
                                                ? _weekDays[routineDay - 1]
                                                : 'el día programado';
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'No puedes acceder todavía. Tu rutina toca el $dayLabel.'),
                                          ),
                                        );
                                        return;
                                      }
                                      final finished = await context.push<bool>(
                                          Uri(
                                              path: '/home/exercise',
                                              queryParameters: {
                                            'id': exerciseId,
                                            'name': exercise['name'].toString(),
                                            'media_url': exercise['media_url']
                                                    ?.toString() ??
                                                '',
                                            'media_mime': exercise['media_mime']
                                                    ?.toString() ??
                                                '',
                                            'muscle_group':
                                                exercise['muscle_group']
                                                        ?.toString() ??
                                                    'Rutina',
                                            'instructions':
                                                exercise['instructions']
                                                        ?.toString() ??
                                                    '',
                                            'sets': exercise['sets'].toString(),
                                            'reps': exercise['reps'].toString(),
                                            'rest_seconds':
                                                exercise['rest_seconds']
                                                    .toString(),
                                            'can_complete':
                                                canCompleteExercise.toString(),
                                            'already_completed':
                                                isCompleted.toString(),
                                            'sets_completed':
                                                ((data['exercise_sets_completed']
                                                                as Map? ??
                                                            {})[exerciseId] ??
                                                        0)
                                                    .toString(),
                                          }).toString());
                                      if (mounted) {
                                        setState(() {
                                          if (finished == true) {
                                            _completedExerciseIds
                                                .add(exerciseId);
                                          }
                                          _load();
                                        });
                                      }
                                    },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(children: [
                                    _exerciseThumbnail(exercise, height: 100),
                                    Positioned(
                                      right: 5,
                                      top: 5,
                                      child: CircleAvatar(
                                        radius: 12,
                                        backgroundColor: AppColors.bgDeep
                                            .withValues(alpha: .8),
                                        child: Icon(
                                            isCompleted
                                                ? Icons.check
                                                : Icons.play_arrow,
                                            size: 16,
                                            color: isCompleted
                                                ? AppColors.accent
                                                : AppColors.white),
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(height: 8),
                                  Text(exercise['name'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          height: 1.1,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 5),
                                  Text(
                                      '${exercise['sets']} series · ${exercise['reps']} reps',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 10)),
                                  Text('${exercise['rest_seconds']} s descanso',
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 10)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  if (exercises.isEmpty)
                    const Text('No hay ejercicios programados para este día.'),
                  if (!historical)
                    MusklButton(
                        label: data['completed_today'] == true
                            ? 'Rutina completada'
                            : 'Finalizar rutina ($completedCount/${exercises.length})',
                        icon: Icons.check,
                        loading: _saving,
                        onPressed: exercises.isEmpty ||
                                data['completed_today'] == true ||
                                (data['scheduled_for_date'] == null &&
                                    completedCount == 0)
                            ? null
                            : _complete),
                ]);
          },
        ),
      ]));
}

class _ExerciseVideo extends StatefulWidget {
  const _ExerciseVideo({required this.url});
  final String url;

  @override
  State<_ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<_ExerciseVideo> {
  late final VideoPlayerController _controller;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller.initialize().then((_) async {
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      if (!mounted) return;
      setState(() {});
      await _controller.play();
    }).catchError((Object error) {
      if (mounted) setState(() => _error = error);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Icon(Icons.broken_image_outlined,
          size: 64, color: AppColors.textMuted);
    }
    if (!_controller.value.isInitialized) {
      return const CircularProgressIndicator(color: AppColors.red);
    }
    final aspectRatio = _controller.value.aspectRatio;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 340),
        child: AspectRatio(
          aspectRatio: aspectRatio > 0 ? aspectRatio : 16 / 9,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}

class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({
    super.key,
    this.id = '1',
    this.name = 'Sprint en cinta',
    this.mediaUrl = '',
    this.mediaMime = '',
    this.muscleGroup = 'Cardio',
    this.instructions = '',
    this.sets = '4',
    this.reps = '30 s',
    this.restSeconds = '60',
    this.canMarkComplete = false,
    this.alreadyCompleted = false,
    this.setsCompleted = 0,
  });
  final String id;
  final String name;
  final String mediaUrl;
  final String mediaMime;
  final String muscleGroup;
  final String instructions;
  final String sets;
  final String reps;
  final String restSeconds;
  final bool canMarkComplete;
  final bool alreadyCompleted;
  final int setsCompleted;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  bool _saving = false;
  bool _exerciseFinished = false;
  late int _setsCompleted = widget.setsCompleted;

  @override
  void initState() {
    super.initState();
    _exerciseFinished = _setsCompleted >= (int.tryParse(widget.sets) ?? 1);
  }

  Future<void> _finishExercise() async {
    final totalSets = int.tryParse(widget.sets) ?? 1;
    if (!widget.canMarkComplete || _setsCompleted >= totalSets || _saving)
      return;
    setState(() => _saving = true);
    try {
      final result = await authController.completeClientExercise(
          exerciseId: widget.id, setsCompleted: _setsCompleted + 1);
      if (!mounted) return;
      final savedSets = result['sets_completed'] as int? ?? _setsCompleted + 1;
      setState(() {
        _setsCompleted = savedSets;
        _exerciseFinished = savedSets >= totalSets;
      });
    } catch (error) {
      if (mounted) {
        final message = error is AuthException
            ? error.message
            : error.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('No se pudo finalizar el ejercicio: $message'),
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Detalle de ejercicio',
      items: _clientNav,
      selected: 1,
      child: _exerciseFinished
          ? _buildExerciseCelebration(context)
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  alignment: Alignment.center,
                  child: widget.mediaUrl.isEmpty
                      ? const SizedBox(
                          width: double.infinity,
                          height: 220,
                          child: Icon(Icons.fitness_center,
                              size: 70, color: AppColors.red),
                        )
                      : widget.mediaMime.startsWith('video/')
                          ? _ExerciseVideo(url: widget.mediaUrl)
                          : SizedBox(
                              width: double.infinity,
                              height: 220,
                              child: Image.network(
                                widget.mediaUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                    Icons.broken_image_outlined,
                                    size: 64,
                                    color: AppColors.textMuted),
                              ),
                            ),
                ),
              ),
              _section(widget.muscleGroup),
              Text(widget.name.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              Row(children: [
                _metric(widget.sets, 'Series'),
                const SizedBox(width: 8),
                _metric(widget.reps, 'Repeticiones'),
                const SizedBox(width: 8),
                _metric(_restTimeLabel(widget.restSeconds), 'Descanso · min:s')
              ]),
              _section('Cómo se hace'),
              MusklCard(
                  child: Text(widget.instructions.isEmpty
                      ? 'Tu entrenador todavía no agregó instrucciones para este ejercicio.'
                      : widget.instructions)),
              const SizedBox(height: 20),
              if (widget.canMarkComplete) ...[
                _section(
                    'Progreso de series · $_setsCompleted de ${int.tryParse(widget.sets) ?? 1}'),
                Wrap(spacing: 8, children: [
                  for (var i = 0; i < (int.tryParse(widget.sets) ?? 1); i++)
                    Chip(
                        avatar: Icon(
                            i < _setsCompleted
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 18),
                        label: Text('Serie ${i + 1}')),
                ]),
              ],
              if (widget.canMarkComplete &&
                  _setsCompleted < (int.tryParse(widget.sets) ?? 1))
                MusklButton(
                    label: 'Finalizar serie ${_setsCompleted + 1}',
                    icon: Icons.check,
                    loading: _saving,
                    onPressed: _saving ? null : _finishExercise)
              else
                MusklCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _setsCompleted >= (int.tryParse(widget.sets) ?? 1)
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _setsCompleted >= (int.tryParse(widget.sets) ?? 1)
                              ? 'Ejercicio finalizado'
                              : 'La sesión de hoy ya se finalizó. Puedes consultar el progreso guardado.',
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                ),
            ]));

  Widget _buildExerciseCelebration(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.45, end: 1),
            duration: const Duration(milliseconds: 650),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.emoji_events_rounded,
                  color: AppColors.accent, size: 82),
            ),
          ),
          const SizedBox(height: 24),
          const Text('¡EJERCICIO COMPLETADO!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text('Terminaste ${widget.name}. ¡Vas con todo!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 28),
          MusklButton(
            label: 'Continuar con la rutina',
            icon: Icons.arrow_forward,
            onPressed: () => context.pop(true),
          ),
        ]),
      );
}

class RoutineCompleteScreen extends StatelessWidget {
  const RoutineCompleteScreen(
      {super.key,
      required this.exerciseCount,
      required this.sessionsThisWeek,
      required this.sessionsTotal,
      this.fullyCompleted = true,
      this.scheduledExerciseCount = 0,
      this.durationSeconds,
      this.date});
  final int exerciseCount;
  final int sessionsThisWeek;
  final int sessionsTotal;
  final bool fullyCompleted;
  final int scheduledExerciseCount;
  final int? durationSeconds;
  final String? date;

  String get durationLabel {
    if (durationSeconds == null) return 'Registrada';
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: fullyCompleted ? 'Rutina completada' : 'Sesión finalizada',
      items: _clientNav,
      selected: 1,
      child: Column(children: [
        const SizedBox(height: 20),
        const Icon(Icons.check_circle, size: 110, color: AppColors.red),
        const SizedBox(height: 14),
        Text(fullyCompleted ? '¡LO LOGRASTE!' : '¡SESIÓN REGISTRADA!',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: AppColors.textAccent)),
        _section(date == null || date!.isEmpty
            ? 'Resumen de hoy'
            : 'Resumen · $date'),
        Row(children: [
          _metric(durationLabel, 'Duración'),
          const SizedBox(width: 8),
          _metric('$exerciseCount', 'Ejercicios'),
          const SizedBox(width: 8),
          _metric('$sessionsThisWeek', 'Sesiones esta semana',
              color: AppColors.bgDeep, background: AppColors.accent)
        ]),
        const SizedBox(height: 16),
        MusklCard(
            selected: true,
            child: Text(
                fullyCompleted
                    ? 'Tu historial ya suma $sessionsTotal sesiones registradas. Tu racha de rutinas completas avanzó.'
                    : 'Se registró tu asistencia y completaste $exerciseCount de $scheduledExerciseCount ejercicios. La sesión quedó cerrada.',
                textAlign: TextAlign.center)),
        const SizedBox(height: 18),
        MusklButton(
            label: 'Ver asistencia',
            onPressed: () => context.push('/home/attendance')),
      ]));
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late int _year, _month;
  late Future<Map<String, dynamic>> _attendance;
  bool _checkingIn = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _year = today.year;
    _month = today.month;
    _load();
  }

  void _load() =>
      _attendance = authController.clientAttendance(year: _year, month: _month);

  void _shiftMonth(int delta) {
    final month = DateTime(_year, _month + delta, 1);
    setState(() {
      _year = month.year;
      _month = month.month;
      _load();
    });
  }

  Future<void> _checkIn() async {
    if (_checkingIn) return;
    setState(() => _checkingIn = true);
    try {
      final result = await authController.checkInClientAttendance();
      if (!mounted) return;
      setState(_load);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['created'] == true
            ? 'Asistencia registrada para hoy.'
            : 'Tu asistencia de hoy ya estaba registrada.'),
      ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('No se pudo registrar la asistencia: $error'),
        ));
      }
    } finally {
      if (mounted) setState(() => _checkingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Mi asistencia',
      items: _clientNav,
      selected: 2,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _attendance,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text('No se pudo cargar la asistencia: ${snapshot.error}',
                style: TextStyle(color: AppColors.textAccent));
          final data = snapshot.data ?? {};
          final rows = (data['days'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          final attendedDates = rows.map((e) => e['date'].toString()).toSet();
          final attended =
              attendedDates.map((date) => DateTime.parse(date).day).toSet();
          final routineDays = (data['routine_days'] as List? ?? [])
              .map((day) => (day as num).toInt())
              .toSet();
          final today = data['today']?.toString() ??
              DateTime.now().toIso8601String().substring(0, 10);
          final nextSession = data['next_session'] is Map
              ? Map<String, dynamic>.from(data['next_session'] as Map)
              : null;
          final movedFrom = nextSession?['scheduled_for_date']?.toString();
          final availableOn = nextSession?['available_on']?.toString();
          final movedDate = DateTime.tryParse(availableOn ?? '');
          final alreadyCheckedIn = attendedDates.contains(today);
          final offset = DateTime(_year, _month, 1).weekday - 1;
          final daysInMonth = DateTime(_year, _month + 1, 0).day;
          final cellCount = ((offset + daysInMonth + 6) ~/ 7) * 7;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: _section('Calendario de asistencias')),
                  IconButton(
                    tooltip: 'Actualizar asistencias',
                    onPressed: () => setState(_load),
                    icon: const Icon(Icons.refresh),
                  ),
                ]),
                if (data['can_check_in'] == true)
                  MusklButton(
                    label: _checkingIn
                        ? 'Registrando...'
                        : alreadyCheckedIn
                            ? 'Asistencia registrada hoy'
                            : 'Registrar asistencia de hoy',
                    icon: alreadyCheckedIn
                        ? Icons.check_circle_outline
                        : Icons.how_to_reg_outlined,
                    onPressed:
                        _checkingIn || alreadyCheckedIn ? null : _checkIn,
                  )
                else if (data['gym_is_open'] == false)
                  MusklCard(
                      child: Row(children: [
                    Icon(Icons.event_busy, color: AppColors.accent),
                    SizedBox(width: 10),
                    Expanded(
                        child: Text(
                            'El gimnasio está cerrado hoy. La asistencia se podrá registrar en un día de apertura.')),
                  ]))
                else
                  MusklCard(
                      child: Row(children: [
                    Icon(Icons.info_outline, color: AppColors.accent),
                    const SizedBox(width: 10),
                    const Expanded(
                        child: Text(
                            'Para registrar una visita, consulta con recepción del gimnasio.')),
                    IconButton(
                        tooltip: 'Ver perfil',
                        onPressed: () => context.push('/home/profile'),
                        icon: const Icon(Icons.chevron_right)),
                  ])),
                if (nextSession != null && movedFrom != availableOn) ...[
                  const SizedBox(height: 8),
                  MusklCard(
                    child: Row(children: [
                      Icon(Icons.update, color: AppColors.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'La sesión pendiente del ${_weekDays[(nextSession['day_number'] as num).toInt() - 1]} se recorrió para hoy. La asistencia contará cuando finalices la rutina.',
                        ),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                MusklCard(
                    child: Column(children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left)),
                        Text(
                            '${[
                              'ENERO',
                              'FEBRERO',
                              'MARZO',
                              'ABRIL',
                              'MAYO',
                              'JUNIO',
                              'JULIO',
                              'AGOSTO',
                              'SEPTIEMBRE',
                              'OCTUBRE',
                              'NOVIEMBRE',
                              'DICIEMBRE'
                            ][_month - 1]} $_year',
                            style: Theme.of(context).textTheme.titleMedium),
                        IconButton(
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right)),
                      ]),
                  const SizedBox(height: 12),
                  const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text('L'),
                        Text('M'),
                        Text('M'),
                        Text('J'),
                        Text('V'),
                        Text('S'),
                        Text('D')
                      ]),
                  const SizedBox(height: 12),
                  for (var row = 0; row < cellCount ~/ 7; row++)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: List.generate(7, (col) {
                              final day = row * 7 + col - offset + 1;
                              if (day < 1 || day > daysInMonth)
                                return const SizedBox(width: 30, height: 32);
                              final date = DateTime(_year, _month, day);
                              final hasAttendance = attended.contains(day);
                              final isRoutineDay =
                                  routineDays.contains(date.weekday) ||
                                      (movedDate != null &&
                                          date.year == movedDate.year &&
                                          date.month == movedDate.month &&
                                          date.day == movedDate.day);
                              return Container(
                                  width: 30,
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: hasAttendance
                                          ? AppColors.red
                                          : Colors.transparent,
                                      border: !hasAttendance && isRoutineDay
                                          ? Border.all(
                                              color: AppColors.accent,
                                              width: 1.5)
                                          : null),
                                  child: Text('$day',
                                      style: TextStyle(
                                          color: hasAttendance
                                              ? AppColors.white
                                              : isRoutineDay
                                                  ? AppColors.accent
                                                  : AppColors.textMuted,
                                          fontSize: 12)));
                            }))),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      _CalendarLegend(
                          color: AppColors.red, label: 'Asistí', filled: true),
                      _CalendarLegend(
                          color: AppColors.accent,
                          label: 'Día de rutina',
                          filled: false),
                    ],
                  ),
                ])),
                _section('Resumen del mes'),
                Row(children: [
                  _metric('${data['total'] ?? rows.length}', 'Asistencias'),
                  const SizedBox(width: 8),
                  _metric('${attended.length}', 'Días asistidos'),
                ]),
                _section('Registro del mes'),
                if (rows.isEmpty)
                  Text('Todavía no hay asistencias registradas este mes.',
                      style: TextStyle(color: AppColors.textMuted)),
                for (final entry in rows.reversed)
                  _record(
                    DateTime.parse(entry['date'].toString()).day.toString() +
                        ' de ${[
                          'enero',
                          'febrero',
                          'marzo',
                          'abril',
                          'mayo',
                          'junio',
                          'julio',
                          'agosto',
                          'septiembre',
                          'octubre',
                          'noviembre',
                          'diciembre'
                        ][DateTime.parse(entry['date'].toString()).month - 1]}',
                    '${DateTime.parse(entry['checked_in_at'].toString()).toLocal().hour.toString().padLeft(2, '0')}:${DateTime.parse(entry['checked_in_at'].toString()).toLocal().minute.toString().padLeft(2, '0')} · ${entry['source'] == 'app' ? 'Registrada en la app' : 'Registrada por el gimnasio'}',
                    icon: Icons.event_available,
                  ),
              ]);
        },
      ));
}

class ClientProfileWorkspaceScreen extends StatefulWidget {
  const ClientProfileWorkspaceScreen({super.key});
  @override
  State<ClientProfileWorkspaceScreen> createState() =>
      _ClientProfileWorkspaceScreenState();
}

class _ClientProfileWorkspaceScreenState
    extends State<ClientProfileWorkspaceScreen> {
  late Future<Map<String, dynamic>> _profile;
  bool _savingProfile = false;
  bool _savingPushPreference = false;

  @override
  void initState() {
    super.initState();
    _profile = authController.clientDashboard();
  }

  Future<void> _editContact(String field, String current) async {
    if (field == 'email') {
      final changed = await context.push<bool>(Uri(
        path: '/home/email',
        queryParameters: {'email': current},
      ).toString());
      if (changed == true && mounted) {
        setState(() => _profile = authController.clientDashboard());
      }
      return;
    }
    const label = 'Teléfono';
    final values =
        await _editProfileFields(context, 'EDITAR $label', [label], [current]);
    if (!mounted || values == null) return;
    await _saveClientProfile(phone: values.first.trim());
  }

  Future<void> _editBio(String current) async {
    final values = await _editProfileFields(
      context,
      'MI BIOGRAFÍA',
      ['Cuéntanos sobre ti'],
      [current],
      multiline: const {0},
    );
    if (!mounted || values == null) return;
    await _saveClientProfile(bio: values.first);
  }

  Future<void> _editClientName(String firstName, String lastName) async {
    final values = await _editProfileFields(
      context,
      'EDITAR NOMBRE',
      ['Nombre', 'Apellidos'],
      [firstName, lastName],
    );
    if (!mounted || values == null) return;
    await _saveClientProfile(firstName: values[0], lastName: values[1]);
  }

  Future<void> _openProfileEditMenu(Map<String, dynamic> data) async {
    final field = await _chooseProfileField(context, [
      const _ProfileEditOption(
        key: 'photo',
        title: 'Foto de perfil',
        value: 'Elegir una foto nueva',
        icon: Icons.camera_alt_outlined,
      ),
      _ProfileEditOption(
        key: 'name',
        title: 'Nombre',
        value: '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'.trim(),
        icon: Icons.person_outline,
      ),
      _ProfileEditOption(
        key: 'email',
        title: 'Correo electrónico',
        value: (data['email'] ?? '').toString(),
        icon: Icons.mail_outline,
      ),
      _ProfileEditOption(
        key: 'phone',
        title: 'Teléfono',
        value: (data['phone'] ?? '').toString(),
        icon: Icons.phone_outlined,
      ),
      _ProfileEditOption(
        key: 'bio',
        title: 'Biografía',
        value: (data['bio'] ?? '').toString(),
        icon: Icons.notes_outlined,
      ),
    ]);
    if (!mounted || field == null) return;
    switch (field) {
      case 'photo':
        await _pickProfilePhoto();
        return;
      case 'name':
        await _editClientName(
          (data['first_name'] ?? '').toString(),
          (data['last_name'] ?? '').toString(),
        );
        return;
      case 'email':
        await _editContact('email', (data['email'] ?? '').toString());
        return;
      case 'phone':
        await _editContact('phone', (data['phone'] ?? '').toString());
        return;
      case 'bio':
        await _editBio((data['bio'] ?? '').toString());
        return;
    }
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final selected = await pickProfilePhoto(context);
      if (!mounted || selected == null) return;
      await _saveClientProfile(
          photoData: base64Encode(selected.bytes),
          photoMime: selected.mimeType);
    } catch (e) {
      _showProfileMessage(_readableProfileError(e));
    }
  }

  Future<void> _saveClientProfile(
      {String? firstName,
      String? lastName,
      String? email,
      String? phone,
      String? bio,
      String? photoData,
      String? photoMime,
      bool removePhoto = false}) async {
    setState(() => _savingProfile = true);
    try {
      final saved = await authController.updateClientProfile(
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          bio: bio,
          photoData: photoData,
          photoMime: photoMime,
          removePhoto: removePhoto);
      if (mounted) {
        setState(() => _profile = Future.value(saved));
        _showProfileMessage('Perfil actualizado.');
      }
    } catch (error) {
      _showProfileMessage(
          'No se pudo actualizar el perfil: ${_readableProfileError(error)}');
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _setPushReminders(bool enabled) async {
    setState(() => _savingPushPreference = true);
    try {
      if (enabled) {
        await pushNotificationService.enableClientReminders();
      } else {
        await pushNotificationService.disableClientReminders();
      }
      if (!mounted) return;
      setState(() => _profile = authController.clientDashboard());
      _showProfileMessage(enabled
          ? 'Notificaciones push activadas en este teléfono.'
          : 'Notificaciones push desactivadas.');
    } catch (error) {
      _showProfileMessage(
          'No se pudo cambiar la preferencia: ${_readableProfileError(error)}');
    } finally {
      if (mounted) setState(() => _savingPushPreference = false);
    }
  }

  void _showProfileMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _readableProfileError(Object error) => error is AuthException
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');

  Future<void> _chooseTrainer() async {
    await context.push('/home/trainers');
    if (mounted) {
      setState(() => _profile = authController.clientDashboard());
    }
  }

  Future<void> _requestDeletion() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('SOLICITAR ELIMINACIÓN'),
              content: const Text(
                  'La solicitud se enviará al administrador del gimnasio.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancelar')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Enviar')),
              ],
            ));
    if (confirmed != true) return;
    try {
      await authController.requestAccountDeletion();
      if (mounted) {
        setState(() => _profile = authController.clientDashboard());
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Solicitud enviada al gimnasio.')));
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo enviar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Mi perfil',
      items: _clientNav,
      selected: 3,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text('No se pudo cargar tu perfil: ${snapshot.error}',
                style: TextStyle(color: AppColors.textAccent));
          final data = snapshot.data ?? {};
          final photo = data['profile_photo_data'];
          final photoBytes =
              photo is String && photo.isNotEmpty ? base64Decode(photo) : null;
          final photoUrl = data['profile_photo_url']?.toString();
          final openingHours = data['gym_opening_hours'];
          final gymAddress = (data['gym_address'] ?? '').toString().trim();
          final gymPhone = (data['gym_phone'] ?? '').toString().trim();
          final gymHours = openingHours is Map
              ? _readGymHours(Map<String, dynamic>.from(openingHours))
              : <String, String>{};
          final hasGymHours = openingHours is Map &&
              (openingHours['display']?.toString().trim().isNotEmpty == true ||
                  _weekDays.any((day) =>
                      openingHours[day]?.toString().trim().isNotEmpty == true));
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_savingProfile) const LinearProgressIndicator(),
                MusklCard(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      ProfilePhotoAvatar(
                          radius: 38,
                          image: photoUrl != null && photoUrl.isNotEmpty
                              ? NetworkImage(photoUrl)
                              : photoBytes == null
                                  ? null
                                  : MemoryImage(photoBytes),
                          name: '${data['first_name']} ${data['last_name']}',
                          allowEdit: false,
                          onEdit: () {}),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text('SOCIO Nº ${data['member_number'] ?? '—'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: .8)),
                            Text(
                                '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'
                                    .trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 17)),
                            Text(
                                (data['email'] ?? '').toString().isEmpty
                                    ? 'Sin correo'
                                    : data['email'].toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                            Text(
                                (data['phone'] ?? '').toString().isEmpty
                                    ? 'Sin teléfono'
                                    : data['phone'].toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                            _profileBioInline((data['bio'] ?? '').toString()),
                          ])),
                      IconButton(
                        tooltip: 'Editar perfil',
                        onPressed: _savingProfile
                            ? null
                            : () => _openProfileEditMenu(data),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: _compactProfileMeta(
                              'CUMPLEAÑOS',
                              _profileDateLabel(data['birth_date']),
                              Icons.cake_outlined)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _compactProfileMeta(
                              'OBJETIVO',
                              (data['goal'] ?? 'Pendiente').toString(),
                              Icons.flag_outlined)),
                    ]),
                  ],
                )),
                ValueListenableBuilder<BirthdayGreeting?>(
                  valueListenable: birthdayGreetingNotifier,
                  builder: (context, greeting, _) => greeting == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: BirthdayGreetingCard(greeting: greeting),
                        ),
                ),
                if ((data['trainer_name'] ?? '')
                    .toString()
                    .trim()
                    .isNotEmpty) ...[
                  _section('Entrenador'),
                  MusklCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        ProfilePhotoAvatar(
                          radius: 23,
                          image: (data['trainer_profile_photo_url'] ?? '')
                                  .toString()
                                  .isEmpty
                              ? null
                              : NetworkImage(
                                  data['trainer_profile_photo_url'].toString(),
                                ),
                          name: data['trainer_name'].toString(),
                          allowEdit: false,
                          onEdit: () {},
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ENTRENADOR ASIGNADO',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .9,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                data['trainer_name'].toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if ((data['gym_name'] ?? '').toString().isNotEmpty ||
                    gymAddress.isNotEmpty ||
                    gymPhone.isNotEmpty ||
                    hasGymHours) ...[
                  _section('Gimnasio'),
                  MusklCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.fitness_center,
                              color: AppColors.red),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TU GIMNASIO',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1)),
                              const SizedBox(height: 3),
                              Text(
                                (data['gym_name'] ?? 'Gimnasio').toString(),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ])),
                  if (gymAddress.isNotEmpty || gymPhone.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    MusklCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.location_on_outlined,
                                color: AppColors.accent, size: 20),
                            const SizedBox(width: 8),
                            Text('DIRECCIÓN',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1)),
                          ]),
                          if (gymAddress.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(gymAddress,
                                style: const TextStyle(
                                    fontSize: 15, height: 1.35)),
                          ],
                          if (gymPhone.isNotEmpty) ...[
                            if (gymAddress.isNotEmpty)
                              const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1)),
                            Row(children: [
                              Icon(Icons.phone_outlined,
                                  color: AppColors.textMuted, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tel. $gymPhone',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _openGymWhatsApp(context, gymPhone),
                                icon: const Icon(Icons.chat_outlined),
                                label: const Text('Escribir por WhatsApp'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.success,
                                  side: BorderSide(
                                      color: AppColors.success
                                          .withValues(alpha: .7)),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (hasGymHours) ...[
                    const SizedBox(height: 9),
                    MusklCard(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.schedule_outlined,
                                color: AppColors.accent, size: 20),
                            const SizedBox(width: 8),
                            Text('HORARIOS',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1)),
                          ]),
                          const SizedBox(height: 10),
                          for (var i = 0; i < _weekDays.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(children: [
                                Expanded(
                                  child: Text(_weekDays[i],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                ),
                                Text(
                                  gymHours[_weekDays[i]] ?? 'Cerrado',
                                  style: TextStyle(
                                    color: (gymHours[_weekDays[i]] ?? 'Cerrado')
                                                .toLowerCase() ==
                                            'cerrado'
                                        ? AppColors.textMuted
                                        : AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
                if ((data['trainer_name'] ?? '').toString().isEmpty)
                  _setting(
                      data['pending_trainer_id'] == null
                          ? 'Elegir entrenador'
                          : 'Cambiar solicitud de entrenador',
                      data['pending_trainer_id'] == null
                          ? 'Solicita que un entrenador te acepte'
                          : 'Pendiente con ${data['pending_trainer_name'] ?? 'el entrenador'}',
                      Icons.fitness_center,
                      onTap: _chooseTrainer),
                _section('Membresía'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: AppColors.red.withValues(alpha: .42)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(Icons.card_membership,
                          color: AppColors.red, size: 25),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TU MEMBRESÍA',
                              style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1)),
                          const SizedBox(height: 4),
                          Text(
                            (data['plan_name'] ?? 'Sin plan asignado')
                                .toString(),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _membershipExpiryText(data['membership_ends_on']),
                            style: TextStyle(
                              color: _membershipExpiryText(
                                data['membership_ends_on'],
                              ).startsWith('Venció')
                                  ? AppColors.red
                                  : AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
                _setting('Cambiar contraseña', 'Actualiza tus credenciales',
                    Icons.lock_outline,
                    onTap: () => context.push('/home/password')),
                _setting(
                    'Avisos del gimnasio',
                    'Consulta los avisos vigentes y anteriores a su vencimiento',
                    Icons.campaign_outlined,
                    onTap: () => context.push('/home/announcements')),
                _setting('Notificaciones', 'Elige qué avisos recibir',
                    Icons.notifications_active_outlined,
                    onTap: () => context.push(
                        _notificationsPath(authController.session?.role))),
                _setting('Apariencia y texto', 'Tema y tamaño de letra',
                    Icons.text_fields_outlined,
                    onTap: () => context.push(
                        _accessibilityPath(authController.session?.role))),
                const SizedBox(height: 8),
                MusklButton(
                    label: 'Cerrar sesión',
                    style: MusklButtonStyle.ghost,
                    onPressed: authController.signOut),
                const SizedBox(height: 10),
                if (data['deletion_request_status'] == 'pending')
                  MusklCard(
                      child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.hourglass_top,
                              color: AppColors.accent),
                          title: const Text('SOLICITUD DE BAJA PENDIENTE'),
                          subtitle: Text(
                              'Enviada ${data['deletion_requested_at'] ?? ''}. El gimnasio aún debe revisarla.'))),
                if (data['deletion_request_status'] != 'pending')
                  MusklButton(
                      label: 'Solicitar eliminación de mi cuenta',
                      icon: Icons.delete_outline,
                      style: MusklButtonStyle.secondary,
                      onPressed: _requestDeletion),
              ]);
        },
      ));
}

class TrainerRequestsScreen extends StatefulWidget {
  const TrainerRequestsScreen({super.key});

  @override
  State<TrainerRequestsScreen> createState() => _TrainerRequestsScreenState();
}

class _TrainerRequestsScreenState extends State<TrainerRequestsScreen> {
  late Future<List<Map<String, dynamic>>> _requests;
  String? _reviewingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _requests = authController.trainerAssignmentRequests();

  Future<void> _review(String requestId, bool accept) async {
    setState(() => _reviewingId = requestId);
    try {
      await authController.reviewTrainerAssignmentRequest(
          requestId: requestId, accept: accept);
      if (!mounted) return;
      setState(_load);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(accept
              ? 'Socio aceptado. Puedes asignarle una rutina desde Mis rutinas.'
              : 'Solicitud rechazada.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo revisar la solicitud: $error')));
      }
    } finally {
      if (mounted) setState(() => _reviewingId = null);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
        title: 'Solicitudes',
        kicker: 'ENTRENADOR',
        items: _trainerNav,
        selected: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: _section('Solicitudes de socios')),
              IconButton(
                tooltip: 'Actualizar solicitudes',
                onPressed: () => setState(_load),
                icon: const Icon(Icons.refresh),
              ),
            ]),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _requests,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return MusklCard(
                    child: Text(
                        'No se pudieron cargar las solicitudes: ${snapshot.error}'),
                  );
                }
                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return const MusklCard(
                      child: Text('No tienes solicitudes pendientes.'));
                }
                return Column(children: [
                  for (final request in requests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MusklCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${request['first_name']} ${request['last_name']}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Socio ${request['member_number'] ?? ''} · ${request['email'] ?? ''}',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 10),
                            Row(children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _reviewingId == null
                                      ? () => _review(
                                          request['id'].toString(), false)
                                      : null,
                                  child: const Text('Rechazar'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _reviewingId == null
                                      ? () => _review(
                                          request['id'].toString(), true)
                                      : null,
                                  child: Text(
                                      _reviewingId == request['id'].toString()
                                          ? 'Guardando…'
                                          : 'Aceptar'),
                                ),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ),
                ]);
              },
            ),
          ],
        ),
      );
}

class TrainerDashboardScreen extends StatefulWidget {
  const TrainerDashboardScreen({super.key});
  @override
  State<TrainerDashboardScreen> createState() => _TrainerDashboardScreenState();
}

class _TrainerDashboardScreenState extends State<TrainerDashboardScreen> {
  String search = '';
  late Future<List<Map<String, dynamic>>> _clients;
  late Future<List<Map<String, dynamic>>> _notifications;
  Timer? _assignmentRequestTimer;

  @override
  void initState() {
    super.initState();
    _loadClients();
    _notifications = authController.trainerNotifications();
    _assignmentRequestTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {
          _notifications = authController.trainerNotifications();
          _loadClients();
        });
      }
    });
  }

  @override
  void dispose() {
    _assignmentRequestTimer?.cancel();
    super.dispose();
  }

  void _loadClients() =>
      _clients = authController.trainerClients(search: search);

  void _openTrainerNotification(Map<String, dynamic> notice) {
    final payload = Map<String, dynamic>.from(notice['payload'] as Map? ?? {});
    if (notice['kind'] == 'gym_announcement' &&
        payload['announcement_id'] != null) {
      context.push(Uri(path: '/trainer/announcements', queryParameters: {
        'id': payload['announcement_id'].toString(),
        'notification_id': notice['id'].toString(),
      }).toString());
    } else if (notice['kind'] == 'client_activity' &&
        payload['client_id'] != null) {
      context.push(Uri(path: '/trainer/client', queryParameters: {
        'id': payload['client_id'].toString(),
        'name': notice['body'].toString().split(' completó').first,
      }).toString());
    } else if (payload['routine_id'] != null) {
      context.push(Uri(path: '/trainer/phases', queryParameters: {
        'id': payload['routine_id'].toString(),
      }).toString());
    }
  }

  Future<void> _dismissTrainerNotification(Map<String, dynamic> notice) async {
    try {
      await authController.markTrainerNotificationRead(
          notificationId: notice['id'].toString());
      if (mounted) {
        setState(() => _notifications = authController.trainerNotifications());
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('No se pudo quitar la notificación: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Mis clientes',
      kicker: 'ENTRENADOR',
      items: _trainerNav,
      selected: 0,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FutureBuilder<List<Map<String, dynamic>>>(
            future: _notifications,
            builder: (context, snapshot) {
              final allNotices = snapshot.data ?? [];
              final announcements = allNotices
                  .where((notice) => notice['kind'] == 'gym_announcement')
                  .toList();
              final notices = allNotices
                  .where((notice) => notice['kind'] != 'gym_announcement')
                  .toList();
              if (allNotices.isEmpty) return const SizedBox.shrink();
              return Column(children: [
                if (announcements.isNotEmpty) ...[
                  _section('Avisos del gimnasio'),
                  for (final notice in announcements)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MusklCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.campaign_outlined,
                              color: AppColors.textAccent),
                          title: Text(notice['title'].toString(),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(notice['body'].toString(),
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          onTap: () => _openTrainerNotification(notice),
                          trailing: IconButton(
                            tooltip: 'Quitar notificación',
                            onPressed: () =>
                                _dismissTrainerNotification(notice),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ),
                    ),
                ],
                if (notices.isNotEmpty) ...[
                  _section('Notificaciones'),
                  for (final notice in notices)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MusklCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.notifications_active_outlined,
                              color: AppColors.accent),
                          title: Text(notice['title'].toString()),
                          subtitle: Text(notice['body'].toString(),
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          onTap: () => _openTrainerNotification(notice),
                          trailing: IconButton(
                            tooltip: 'Quitar notificación',
                            onPressed: () =>
                                _dismissTrainerNotification(notice),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ),
                    ),
                ],
              ]);
            }),
        _section('Clientes asignados'),
        _SearchField(
            hint: 'Buscar cliente por nombre o correo',
            onChanged: (v) => setState(() {
                  search = v;
                  _loadClients();
                })),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _clients,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()));
            if (snapshot.hasError)
              return Text(
                  'No se pudieron cargar tus clientes: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            final clients = snapshot.data ?? [];
            final today = DateTime.now();
            final atRisk = clients.where((client) {
              final expiry = DateTime.tryParse(
                  client['membership_ends_on']?.toString() ?? '');
              return expiry != null && expiry.difference(today).inDays <= 7;
            }).length;
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    _metric('${clients.length}', 'Clientes'),
                    const SizedBox(width: 8),
                    _metric('${clients.length}', 'Activos',
                        color: AppColors.red),
                    const SizedBox(width: 8),
                    _metric('$atRisk', 'En riesgo', color: AppColors.accent),
                  ]),
                  for (final client in clients)
                    _record('${client['first_name']} ${client['last_name']}',
                        '${client['routine_name'] ?? 'Sin rutina'} · ${client['membership_plan'] ?? 'Sin membresía'}\nVisitas al gimnasio en 7 días: ${client['attendance_7d'] ?? 0}',
                        icon: Icons.person_outline,
                        onTap: () => context.push(
                                Uri(path: '/trainer/client', queryParameters: {
                              'name':
                                  '${client['first_name']} ${client['last_name']}',
                              'id': client['id'].toString(),
                              'member':
                                  (client['member_number'] ?? '').toString()
                            }).toString())),
                  if (clients.isEmpty)
                    const Text('Todavía no tienes clientes asignados.'),
                ]);
          },
        ),
      ]));
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, this.onChanged});
  final String hint;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none)));
}

class TrainerClientDetailScreen extends StatefulWidget {
  const TrainerClientDetailScreen(
      {super.key, this.name = 'Cliente', required this.clientId});
  final String name;
  final String clientId;
  @override
  State<TrainerClientDetailScreen> createState() =>
      _TrainerClientDetailScreenState();
}

class _TrainerClientDetailScreenState extends State<TrainerClientDetailScreen> {
  late Future<Map<String, dynamic>> _client;

  @override
  void initState() {
    super.initState();
    _client = authController.trainerClient(clientId: widget.clientId);
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Detalle de cliente',
      items: _trainerNav,
      selected: 0,
      child: FutureBuilder<Map<String, dynamic>>(
          future: _client,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text('No se pudo cargar el cliente: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            }
            final client = snapshot.data ?? {};
            final dates = (client['attendance_7d_dates'] as List? ?? [])
                .map((date) => date.toString().substring(0, 10))
                .toSet();
            final labels = <String>[];
            final present = <bool>[];
            for (var offset = 6; offset >= 0; offset--) {
              final date = DateTime.now().subtract(Duration(days: offset));
              labels.add(['L', 'M', 'M', 'J', 'V', 'S', 'D'][date.weekday - 1]);
              present
                  .add(dates.contains(date.toIso8601String().substring(0, 10)));
            }
            final fullName = client['first_name'] == null
                ? widget.name
                : '${client['first_name']} ${client['last_name']}';
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MusklCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(fullName.toUpperCase(),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w900)),
                        Text(
                            'Socio ${client['member_number'] ?? ''} · ${client['goal'] ?? 'Objetivo pendiente'}'),
                        Text(
                            '${client['membership_plan'] ?? 'Sin membresía'} · vence ${client['membership_ends_on'] ?? 'sin fecha'}'),
                        const SizedBox(height: 12),
                        Row(children: [
                          _metric('${client['workouts_7d'] ?? 0}',
                              'Rutinas completas · 7 días',
                              color: AppColors.accent),
                          const SizedBox(width: 8),
                          _metric('${client['attendance_total'] ?? 0}',
                              'Asistencias'),
                          const SizedBox(width: 8),
                          _metric('${client['workouts_total'] ?? 0}', 'Rutinas',
                              color: AppColors.accent)
                        ])
                      ])),
                  _section('Asistencia semanal'),
                  MusklCard(
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                        for (var i = 0; i < 7; i++)
                          Column(children: [
                            Text(labels[i]),
                            Icon(
                                present[i]
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: present[i]
                                    ? AppColors.red
                                    : AppColors.textMuted),
                          ])
                      ])),
                  _section('Rutina activa'),
                  _record(
                      (client['routine_name'] ?? 'Sin rutina asignada')
                          .toString(),
                      client['phase_number'] == null
                          ? 'Sin fase publicada'
                          : 'Fase ${client['phase_number']} · ${client['routine_goal'] ?? client['goal'] ?? ''} · ${client['days_per_week'] ?? '—'} días',
                      onTap: () => context.push('/trainer/routines')),
                  MusklButton(
                      label: 'Asignar otra rutina',
                      icon: Icons.swap_horiz,
                      onPressed: () => context.push('/trainer/routines')),
                ]);
          }));
}

Widget _routineVisualCard({
  required String name,
  required String goal,
  required Object? days,
  required Object? clients,
  required VoidCallback onTap,
  Widget? action,
}) {
  final normalizedGoal = goal.toLowerCase();
  final goalIcon = normalizedGoal.contains('fuerza')
      ? Icons.bolt
      : normalizedGoal.contains('resistencia')
          ? Icons.speed
          : normalizedGoal.contains('peso')
              ? Icons.monitor_weight_outlined
              : Icons.fitness_center;
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        height: 112,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surfaceRaised, AppColors.surface],
          ),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.surfaceHigh),
        ),
        child: Row(children: [
          Container(
            width: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 9, 9, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(goalIcon, color: AppColors.textAccent, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(goal.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: AppColors.textAccent,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .4)),
                    ),
                    if (action != null) action,
                  ]),
                  const Spacer(),
                  Text(name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.calendar_month_outlined,
                        color: AppColors.textMuted, size: 12),
                    const SizedBox(width: 4),
                    Text('$days días',
                        style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 12),
                    Icon(Icons.people_outline,
                        color: AppColors.textMuted, size: 12),
                    const SizedBox(width: 4),
                    Text('$clients socios',
                        style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ]),
                ],
              ),
            ),
          ),
        ]),
      ),
    ),
  );
}

Widget _routineListHeader({
  required BuildContext context,
  required String count,
  required String title,
  required String createRoute,
}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(count,
                style: TextStyle(
                    color: AppColors.textAccent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4)),
            Text(title.toUpperCase(),
                style: const TextStyle(
                    fontSize: 24, height: 1.05, fontWeight: FontWeight.w900)),
          ]),
        ),
        IconButton.filled(
          tooltip: 'Crear rutina',
          onPressed: () => context.push(createRoute),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.red,
            foregroundColor: AppColors.bgDeep,
            fixedSize: const Size(42, 42),
          ),
          icon: const Icon(Icons.add, size: 23),
        ),
      ]),
    );

class TrainerRoutinesScreen extends StatefulWidget {
  const TrainerRoutinesScreen({super.key});
  @override
  State<TrainerRoutinesScreen> createState() => _TrainerRoutinesScreenState();
}

class _TrainerRoutinesScreenState extends State<TrainerRoutinesScreen> {
  late Future<List<Map<String, dynamic>>> _routines;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _routines = authController.trainerRoutines();

  Future<void> _publish(Map<String, dynamic> routine) async {
    try {
      await authController.publishTrainerRoutine(
          routineId: routine['id'].toString());
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rutina publicada para asignar.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo publicar: $e')));
      }
    }
  }

  Future<void> _assign(Map<String, dynamic> routine) async {
    try {
      final clients = await authController.trainerClients();
      if (!mounted) return;
      if (clients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No tienes clientes activos asignados.')));
        return;
      }
      final client = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(title: Text('ASIGNAR O CAMBIAR RUTINA')),
              for (final item in clients)
                ListTile(
                  title: Text('${item['first_name']} ${item['last_name']}'),
                  subtitle: Text(
                    (item['routine_name'] ?? '').toString().trim().isEmpty
                        ? 'Socio ${item['member_number'] ?? ''} · Sin rutina actual'
                        : 'Socio ${item['member_number'] ?? ''} · Rutina actual: ${item['routine_name']}',
                  ),
                  onTap: () => Navigator.pop(context, item),
                ),
            ],
          ),
        ),
      );
      if (client == null || !mounted) return;
      await authController.assignTrainerRoutine(
          routineId: routine['id'].toString(),
          phaseId: routine['phase_id'].toString(),
          clientId: client['id'].toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Rutina asignada a ${client['first_name']}. Su rutina anterior quedó en el historial.')));
        setState(_reload);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo asignar la rutina: $e')));
      }
    }
  }

  Future<void> _deleteRoutine(Map<String, dynamic> routine) async {
    final assigned = (routine['assigned_clients'] as num?)?.toInt() ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar rutina'),
        content: Text(assigned == 0
            ? 'La rutina dejará de aparecer en el catálogo. Sus fases e historial se conservarán.'
            : 'Hay $assigned socios con esta rutina. Se les quitará la rutina activa y se conservará su historial. La rutina dejará de aparecer en el catálogo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await authController.deleteTrainerRoutine(
          routineId: routine['id'].toString());
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rutina eliminada del catálogo.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo eliminar la rutina: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Mis rutinas',
      items: _trainerNav,
      selected: 1,
      showAppBar: false,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _routines,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Column(children: [
              _routineListHeader(
                  context: context,
                  count: 'CARGANDO',
                  title: 'Mis rutinas',
                  createRoute: '/trainer/routine/new'),
              const Center(child: CircularProgressIndicator()),
            ]);
          }
          if (snapshot.hasError) {
            return Column(children: [
              _routineListHeader(
                  context: context,
                  count: 'MIS PLANES',
                  title: 'Mis rutinas',
                  createRoute: '/trainer/routine/new'),
              Text('No se pudieron cargar las rutinas: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent)),
            ]);
          }
          final routines = snapshot.data ?? [];
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _routineListHeader(
                    context: context,
                    count: '${routines.length} ACTIVAS',
                    title: 'Mis rutinas',
                    createRoute: '/trainer/routine/new'),
                if (routines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Text('Todavía no has creado rutinas.'),
                  ),
                for (final routine in routines)
                  _routineVisualCard(
                    name: routine['name'].toString(),
                    goal: routine['goal'].toString(),
                    days: routine['days_per_week'] ?? '—',
                    clients: routine['assigned_clients'] ?? 0,
                    onTap: () => context.push(Uri(
                            path: '/trainer/phases',
                            queryParameters: {'id': routine['id'].toString()})
                        .toString()),
                    action: PopupMenuButton<String>(
                      tooltip: 'Acciones de rutina',
                      padding: EdgeInsets.zero,
                      iconSize: 16,
                      icon: Icon(Icons.edit_outlined, color: AppColors.white),
                      onSelected: (value) {
                        if (value == 'publish') _publish(routine);
                        if (value == 'assign') _assign(routine);
                        if (value == 'delete') _deleteRoutine(routine);
                        if (value == 'open') {
                          context.push(Uri(
                              path: '/trainer/phases',
                              queryParameters: {
                                'id': routine['id'].toString()
                              }).toString());
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                            value: 'open', child: Text('Abrir rutina')),
                        if (routine['phase_status'] != 'published')
                          const PopupMenuItem(
                              value: 'publish', child: Text('Publicar rutina'))
                        else
                          const PopupMenuItem(
                              value: 'assign',
                              child: Text('Asignar o cambiar socio')),
                        const PopupMenuItem(
                            value: 'delete', child: Text('Eliminar rutina')),
                      ],
                    ),
                  ),
              ]);
        },
      ));
}

class CreateRoutineScreen extends StatefulWidget {
  const CreateRoutineScreen(
      {super.key, this.routineId, this.phaseId, this.adminMode = false});
  final String? routineId;
  final String? phaseId;
  final bool adminMode;
  @override
  State<CreateRoutineScreen> createState() => _CreateRoutineScreenState();
}

class _CreateRoutineScreenState extends State<CreateRoutineScreen> {
  final name = TextEditingController();
  String goal = 'Masa muscular';
  final Set<String> selectedDays = {'LUN', 'MIÉ', 'VIE'};
  final Map<String, List<Map<String, dynamic>>> exercisesByDay = {};
  String activeDay = 'LUN';
  bool saving = false;
  bool loadingPhaseTemplate = false;
  bool loadingGymSchedule = true;
  Set<int> openGymDays = {1, 2, 3, 4, 5, 6, 7};
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadGymSchedule();
    if (widget.routineId != null) _loadPhaseTemplate();
  }

  Future<void> _loadGymSchedule() async {
    try {
      final profile = widget.adminMode
          ? await authController.adminGym()
          : await authController.trainerProfile();
      if (!mounted) return;
      final schedule = profile['gym_opening_hours'] ?? profile['opening_hours'];
      final available = _openGymWeekdays(schedule);
      const dayNumbers = {
        'LUN': 1,
        'MAR': 2,
        'MIÉ': 3,
        'JUE': 4,
        'VIE': 5,
        'SÁB': 6,
        'DOM': 7,
      };
      setState(() {
        openGymDays = available;
        loadingGymSchedule = false;
        selectedDays.removeWhere((day) => !available.contains(dayNumbers[day]));
        exercisesByDay
            .removeWhere((day, _) => !available.contains(dayNumbers[day]));
        if (selectedDays.length < 3) {
          for (final day in dayNumbers.keys) {
            if (available.contains(dayNumbers[day])) selectedDays.add(day);
            if (selectedDays.length >= 3) break;
          }
        }
        if (selectedDays.isNotEmpty && !selectedDays.contains(activeDay)) {
          activeDay = selectedDays.first;
        } else if (selectedDays.isEmpty) {
          activeDay = '';
        }
      });
    } catch (_) {
      if (mounted) setState(() => loadingGymSchedule = false);
    }
  }

  Future<void> _loadPhaseTemplate() async {
    setState(() => loadingPhaseTemplate = true);
    try {
      final routine = widget.adminMode
          ? await authController.adminRoutine(routineId: widget.routineId!)
          : await authController.trainerRoutine(routineId: widget.routineId!);
      final phases = (routine['phases'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final exercises = (routine['exercises'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      if (!mounted) return;
      if (phases.isEmpty) throw StateError('No encontramos fases anteriores.');
      final editing = widget.phaseId != null;
      final targetPhase = editing
          ? phases
              .firstWhere((phase) => phase['id'].toString() == widget.phaseId)
          : phases.last;
      final phaseNumber =
          int.tryParse(targetPhase['phase_number'].toString()) ?? 1;
      final activeDays = exercises
          .where((exercise) =>
              int.tryParse(exercise['phase_number'].toString()) ==
                  phaseNumber &&
              (loadingGymSchedule ||
                  openGymDays.contains(
                      int.tryParse(exercise['day_number'].toString()))))
          .map((exercise) => int.tryParse(exercise['day_number'].toString()))
          .whereType<int>()
          .toSet()
          .toList()
        ..sort();
      const dayLabels = {
        1: 'LUN',
        2: 'MAR',
        3: 'MIÉ',
        4: 'JUE',
        5: 'VIE',
        6: 'SÁB',
        7: 'DOM'
      };
      setState(() {
        selectedDays
          ..clear()
          ..addAll(
              activeDays.map((day) => dayLabels[day]!).whereType<String>());
        if (selectedDays.isEmpty && loadingGymSchedule) {
          selectedDays.addAll(['LUN', 'MIÉ', 'VIE']);
        }
        if (selectedDays.isNotEmpty) activeDay = selectedDays.first;
        name.text = editing
            ? targetPhase['name'].toString()
            : 'Fase ${phaseNumber + 1}';
        if (editing) {
          for (final exercise in exercises.where((exercise) =>
              int.tryParse(exercise['phase_number'].toString()) ==
              phaseNumber)) {
            const labels = {
              1: 'LUN',
              2: 'MAR',
              3: 'MIÉ',
              4: 'JUE',
              5: 'VIE',
              6: 'SÁB',
              7: 'DOM'
            };
            final day = labels[int.tryParse(exercise['day_number'].toString())];
            if (day == null) continue;
            exercisesByDay.putIfAbsent(day, () => []).add({
              ...exercise,
              'catalog_id': exercise['catalog_id'],
              'sets': exercise['sets'] ?? 4,
              'reps': exercise['reps'] ?? '8-12',
              'rest_seconds': exercise['rest_seconds'] ?? 60,
            });
          }
        }
        loadingPhaseTemplate = false;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          loadingPhaseTemplate = false;
          error = 'No se pudo preparar la fase: $e';
        });
    }
  }

  Future<void> _addExercise() async {
    final searchController = TextEditingController();
    var results = widget.adminMode
        ? authController.adminExerciseCatalog()
        : authController.trainerExerciseCatalog();
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .78,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 16, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buscar ejercicio',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: searchController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Nombre, grupo muscular o equipo',
                    ),
                    onChanged: (value) => setSheetState(() => results = widget
                            .adminMode
                        ? authController.adminExerciseCatalog(search: value)
                        : authController.trainerExerciseCatalog(search: value)),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: results,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                              child:
                                  Text('No se pudo buscar: ${snapshot.error}'));
                        }
                        final rows = snapshot.data ?? [];
                        if (rows.isEmpty) {
                          return const Center(
                              child:
                                  Text('No hay ejercicios con esa búsqueda.'));
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: rows.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: .82,
                          ),
                          itemBuilder: (context, index) {
                            final exercise = rows[index];
                            return MusklCard(
                              padding: const EdgeInsets.all(9),
                              onTap: () =>
                                  Navigator.pop(sheetContext, exercise),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _exerciseThumbnail(exercise, height: 100),
                                  const SizedBox(height: 8),
                                  Text(exercise['name'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          height: 1.1,
                                          fontWeight: FontWeight.w800)),
                                  const Spacer(),
                                  Text(exercise['muscle_group'].toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: AppColors.textAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700)),
                                  Text(exercise['equipment'].toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 10)),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    searchController.dispose();
    if (selected != null && mounted) {
      final values = await _routineExerciseValues(context);
      if (values == null || !mounted) return;
      setState(() {
        exercisesByDay.putIfAbsent(activeDay, () => []).add({
          ...selected,
          'catalog_id': selected['catalog_id'] ?? selected['id'],
          'sets': values['sets'],
          'reps': values['reps'],
          'rest_seconds': values['rest_seconds']
        });
        error = null;
      });
    }
  }

  Future<void> _editScheduledDays() async {
    if (widget.routineId != null || loadingGymSchedule) return;
    final draft = Set<String>.from(selectedDays);
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('DÍAS PROGRAMADOS',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Selecciona de 3 a 6 días para la rutina.'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                children: ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM']
                    .where((day) => openGymDays.contains(const {
                          'LUN': 1,
                          'MAR': 2,
                          'MIÉ': 3,
                          'JUE': 4,
                          'VIE': 5,
                          'SÁB': 6,
                          'DOM': 7,
                        }[day]))
                    .map((day) => FilterChip(
                          label: Text(day),
                          selected: draft.contains(day),
                          onSelected: (selected) => setSheetState(() {
                            if (selected) {
                              if (draft.length >= 6) {
                                ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Una rutina puede tener máximo 6 días.'),
                                  ),
                                );
                                return;
                              }
                              draft.add(day);
                            } else {
                              draft.remove(day);
                            }
                          }),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: draft.length < 3
                      ? null
                      : () => Navigator.pop(sheetContext, draft),
                  child: const Text('Aplicar días'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      final removed = selectedDays.difference(result);
      for (final day in removed) {
        exercisesByDay.remove(day);
      }
      selectedDays
        ..clear()
        ..addAll(result);
      if (!selectedDays.contains(activeDay)) activeDay = selectedDays.first;
    });
  }

  Future<void> _saveRoutine() async {
    if (saving || loadingPhaseTemplate || loadingGymSchedule) return;
    const dayNumber = {
      'LUN': 1,
      'MAR': 2,
      'MIÉ': 3,
      'JUE': 4,
      'VIE': 5,
      'SÁB': 6,
      'DOM': 7
    };
    if (openGymDays.length < 3 ||
        selectedDays.length < 3 ||
        selectedDays.any((day) => !openGymDays.contains(dayNumber[day]))) {
      setState(() => error =
          'La rutina debe usar al menos tres días en que el gimnasio esté abierto.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final phaseDays = selectedDays.map((day) => dayNumber[day]!).toList()
        ..sort();
      final List<Map<String, dynamic>> phaseExercises = [
        for (final day in selectedDays)
          for (final exercise in exercisesByDay[day] ?? [])
            <String, dynamic>{...exercise, 'day_number': dayNumber[day]},
      ];
      if (widget.routineId == null) {
        if (widget.adminMode) {
          await authController.createAdminRoutine(
              name: name.text.trim(),
              goal: goal,
              days: phaseDays,
              exercises: phaseExercises);
        } else {
          await authController.createTrainerRoutine(
              name: name.text.trim(),
              goal: goal,
              days: phaseDays,
              exercises: phaseExercises);
        }
        if (!mounted) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context
              .go(widget.adminMode ? '/admin/routines' : '/trainer/routines');
        }
      } else if (widget.phaseId != null) {
        if (widget.adminMode) {
          await authController.updateAdminPhase(
              routineId: widget.routineId!,
              phaseId: widget.phaseId!,
              name: name.text.trim(),
              days: phaseDays,
              exercises: phaseExercises);
        } else {
          await authController.updateTrainerPhase(
              routineId: widget.routineId!,
              phaseId: widget.phaseId!,
              name: name.text.trim(),
              days: phaseDays,
              exercises: phaseExercises);
        }
        if (!mounted) return;
        context.pop(true);
      } else {
        if (widget.adminMode) {
          await authController.createAdminPhase(
              routineId: widget.routineId!,
              name: name.text.trim(),
              days: phaseDays,
              exercises: phaseExercises);
        } else {
          await authController.createTrainerPhase(
              routineId: widget.routineId!,
              name: name.text.trim(),
              days: phaseDays,
              exercises: phaseExercises);
        }
        if (!mounted) return;
        context.pop(true);
      }
    } catch (e) {
      if (mounted) setState(() => error = 'No se pudo guardar la rutina: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _routineMetric(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Column(children: [
            Text(label.toUpperCase(),
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .7)),
            const SizedBox(height: 3),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final phaseMode = widget.routineId != null;
    final editingPhase = widget.phaseId != null;
    final canSave = !loadingGymSchedule &&
        openGymDays.length >= 3 &&
        selectedDays.length >= 3 &&
        selectedDays.every((day) => (exercisesByDay[day] ?? []).isNotEmpty) &&
        name.text.trim().isNotEmpty &&
        !saving &&
        !loadingPhaseTemplate;
    final dayLabels = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return WorkspacePage(
      title: editingPhase
          ? 'Editar fase'
          : phaseMode
              ? 'Nueva fase'
              : 'Nueva rutina',
      items: widget.adminMode ? _adminNav : _trainerNav,
      selected: 2,
      showAppBar: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconButton.filledTonal(
            tooltip: 'Volver',
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(
                    widget.adminMode ? '/admin/routines' : '/trainer/routines'),
            icon: const Icon(Icons.arrow_back_ios_new, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(phaseMode ? 'CREAR / EDITAR FASE' : 'CREAR / EDITAR',
                  style: TextStyle(
                      color: AppColors.textAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5)),
              Text(
                  editingPhase
                      ? 'EDITAR FASE'
                      : phaseMode
                          ? 'NUEVA FASE'
                          : 'NUEVA RUTINA',
                  style: const TextStyle(
                      fontSize: 24, height: 1.05, fontWeight: FontWeight.w900)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        _routineLabel(phaseMode ? 'NOMBRE DE LA FASE' : 'NOMBRE DE LA RUTINA'),
        const SizedBox(height: 7),
        TextField(
          controller: name,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: phaseMode ? 'Ej. Fase 2' : 'Ej. Hipertrofia 6 días',
            prefixIcon: const Icon(Icons.assignment_outlined, size: 19),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColors.surfaceHigh),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            ),
          ),
        ),
        if (!phaseMode) ...[
          const SizedBox(height: 14),
          _routineLabel('OBJETIVO'),
          const SizedBox(height: 7),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final option in [
                'Bajar de peso',
                'Masa muscular',
                'Resistencia',
                'Fuerza'
              ]) ...[
                ChoiceChip(
                  label: Text(option),
                  selected: goal == option,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => goal = option),
                  selectedColor: AppColors.red,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                      color: goal == option
                          ? AppColors.red
                          : AppColors.surfaceHigh),
                  labelStyle: TextStyle(
                      color: goal == option
                          ? AppColors.white
                          : AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 6),
              ],
            ]),
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _routineLabel('DÍAS DE ENTRENAMIENTO')),
          if (!phaseMode)
            TextButton.icon(
              onPressed: _editScheduledDays,
              icon: const Icon(Icons.tune, size: 16),
              label: Text('${selectedDays.length} días'),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            ),
        ]),
        if (loadingGymSchedule)
          const LinearProgressIndicator(color: AppColors.red),
        if (!loadingGymSchedule && openGymDays.length < 3)
          const MusklCard(
              child: Text(
                  'El gimnasio debe tener al menos tres días abiertos por semana para crear una rutina.')),
        if (phaseMode && loadingPhaseTemplate)
          const LinearProgressIndicator(color: AppColors.red),
        if (phaseMode && !loadingPhaseTemplate)
          Padding(
            padding: EdgeInsets.only(bottom: 7),
            child: Text('Se conservan los días de la rutina.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final day in dayLabels.where((day) =>
                selectedDays.contains(day) &&
                openGymDays.contains(const {
                  'LUN': 1,
                  'MAR': 2,
                  'MIÉ': 3,
                  'JUE': 4,
                  'VIE': 5,
                  'SÁB': 6,
                  'DOM': 7,
                }[day]))) ...[
              _routineDayChip(
                  day, activeDay == day, () => setState(() => activeDay = day)),
              const SizedBox(width: 7),
            ],
          ]),
        ),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: _routineLabel('EJERCICIOS · $activeDay')),
          TextButton.icon(
            onPressed: saving || loadingPhaseTemplate ? null : _addExercise,
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Agregar'),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
          ),
        ]),
        if ((exercisesByDay[activeDay] ?? []).isNotEmpty)
          LayoutBuilder(builder: (context, constraints) {
            final tileWidth = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0;
                    i < (exercisesByDay[activeDay] ?? []).length;
                    i++)
                  SizedBox(
                    width: tileWidth,
                    child:
                        _routineExerciseCard(exercisesByDay[activeDay]![i], i),
                  ),
              ],
            );
          }),
        if ((exercisesByDay[activeDay] ?? []).isEmpty)
          MusklCard(
            child: Row(children: [
              Icon(Icons.fitness_center, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                  child: Text('Agrega ejercicios para este día.',
                      style: TextStyle(color: AppColors.textMuted))),
              IconButton(
                tooltip: 'Agregar ejercicio',
                onPressed: saving || loadingPhaseTemplate ? null : _addExercise,
                icon:
                    const Icon(Icons.add_circle_outline, color: AppColors.red),
              ),
            ]),
          ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(error!, style: TextStyle(color: AppColors.textAccent)),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: MusklButton(
            label: editingPhase
                ? 'Guardar cambios'
                : phaseMode
                    ? 'Guardar fase'
                    : 'Guardar rutina',
            icon: Icons.save_outlined,
            loading: saving,
            onPressed: canSave ? _saveRoutine : null,
          ),
        ),
      ]),
    );
  }

  Widget _routineLabel(String value) => Text(value,
      style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.15));

  Widget _routineDayChip(String day, bool selected, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 43,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.red : AppColors.surface,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
                color: selected ? AppColors.red : AppColors.surfaceHigh),
          ),
          child: Text(day,
              style: TextStyle(
                  color: selected
                      ? AppColors.buttonForeground
                      : AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900)),
        ),
      );

  Widget _routineExerciseCard(Map<String, dynamic> exercise, int index) =>
      Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceHigh),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            _exerciseThumbnail(exercise, height: 100),
            Positioned(
              top: 3,
              right: 3,
              child: IconButton.filledTonal(
                tooltip: 'Quitar ejercicio',
                visualDensity: VisualDensity.compact,
                onPressed: saving
                    ? null
                    : () => setState(
                        () => exercisesByDay[activeDay]!.removeAt(index)),
                icon: const Icon(Icons.close, size: 16),
              ),
            ),
          ]),
          const SizedBox(height: 7),
          Text(exercise['name'].toString(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12, height: 1.1, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Row(children: [
            _routineMetric('Series', exercise['sets'].toString()),
            const SizedBox(width: 4),
            _routineMetric('Reps', exercise['reps'].toString()),
          ]),
          const SizedBox(height: 4),
          Text('Descanso · ${exercise['rest_seconds']} s',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700)),
        ]),
      );
}

class _PrototypeSettings {
  static String gymName = '';
  static String gymAddress = '';
  static String gymPhone = '';
  static Map<String, String> hours = {
    for (final day in _weekDays) day: 'Cerrado',
  };
}

const _weekDays = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo'
];

String _formatGymHours(Map<String, dynamic> hours) => _weekDays
    .map((day) => '$day: ${hours[day]?.toString() ?? 'Cerrado'}')
    .join('\n');

Map<String, String> _readGymHours(Map<String, dynamic> value) {
  final result = {for (final day in _weekDays) day: 'Cerrado'};
  for (final day in _weekDays) {
    final schedule = value[day]?.toString();
    if (schedule != null && schedule.isNotEmpty) result[day] = schedule;
  }
  final legacy = value['display']?.toString();
  if (legacy != null) {
    for (final line in legacy.split('\n')) {
      final parts = line.split(':');
      if (parts.length < 2) continue;
      final label = parts.first.trim().toLowerCase();
      final schedule = parts.skip(1).join(':').trim();
      final range = RegExp(
              r'^(lunes|martes|miércoles|jueves|viernes|sábado|domingo)\s+a\s+(lunes|martes|miércoles|jueves|viernes|sábado|domingo)$',
              caseSensitive: false)
          .firstMatch(label);
      if (range != null) {
        final start = _weekDays.indexWhere(
            (d) => d.toLowerCase() == range.group(1)!.toLowerCase());
        final end = _weekDays.indexWhere(
            (d) => d.toLowerCase() == range.group(2)!.toLowerCase());
        if (start >= 0 && end >= start) {
          for (var i = start; i <= end; i++) {
            result[_weekDays[i]] = schedule;
          }
        }
      } else {
        for (final day in _weekDays) {
          if (day.toLowerCase() == label) result[day] = schedule;
        }
      }
    }
  }
  return result;
}

Set<int> _openGymWeekdays(Object? schedule) {
  if (schedule is! Map || schedule.isEmpty) {
    return {1, 2, 3, 4, 5, 6, 7};
  }
  final hours = _readGymHours(Map<String, dynamic>.from(schedule));
  return {
    for (var i = 0; i < _weekDays.length; i++)
      if ((hours[_weekDays[i]] ?? 'Cerrado').trim().isNotEmpty &&
          (hours[_weekDays[i]] ?? 'Cerrado').trim().toLowerCase() != 'cerrado')
        i + 1,
  };
}

class _GymDayHoursEditor extends StatelessWidget {
  const _GymDayHoursEditor(
      {required this.day, required this.value, required this.onChanged});

  final String day;
  final String value;
  final ValueChanged<String> onChanged;

  Future<void> _pickTime(BuildContext context, {required bool opening}) async {
    final parts = value.split(RegExp(r'[–-]'));
    final current = parts.length == 2
        ? (opening ? parts.first.trim() : parts.last.trim())
        : opening
            ? '05:00'
            : '23:00';
    final parsed = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parsed.first) ?? (opening ? 5 : 23),
      minute: parsed.length > 1 ? int.tryParse(parsed[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    final start = opening
        ? formatted
        : (parts.length == 2 ? parts.first.trim() : '05:00');
    final end =
        opening ? (parts.length == 2 ? parts.last.trim() : '23:00') : formatted;
    onChanged('$start–$end');
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = value.toLowerCase() != 'cerrado';
    final parts = value.split(RegExp(r'[–-]'));
    return Column(children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(day),
        subtitle: Text(isOpen ? value : 'No se labora'),
        value: isOpen,
        onChanged: (enabled) => onChanged(enabled ? '05:00–23:00' : 'Cerrado'),
      ),
      if (isOpen)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickTime(context, opening: true),
                icon: const Icon(Icons.access_time),
                label: Text(
                    'De ${parts.isNotEmpty ? parts.first.trim() : '05:00'}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickTime(context, opening: false),
                icon: const Icon(Icons.access_time),
                label:
                    Text('A ${parts.length > 1 ? parts.last.trim() : '23:00'}'),
              ),
            ),
          ]),
        ),
      const Divider(height: 1),
    ]);
  }
}

Future<void> _showCertificationPreview(
  BuildContext context, {
  required String title,
  required String url,
}) async {
  final extension = title.split('.').last.toLowerCase();
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          leading: IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: const Icon(Icons.close),
          ),
        ),
        body: extension == 'pdf'
            ? PdfViewer.uri(Uri.parse(url))
            : InteractiveViewer(
                minScale: 0.5,
                maxScale: 5,
                child: Center(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : const Center(child: CircularProgressIndicator()),
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text('No se pudo cargar la imagen.'),
                    ),
                  ),
                ),
              ),
      ),
    ),
  );
}

class TrainerSettingsScreen extends StatefulWidget {
  const TrainerSettingsScreen({super.key});
  @override
  State<TrainerSettingsScreen> createState() => _TrainerSettingsScreenState();
}

class _TrainerSettingsScreenState extends State<TrainerSettingsScreen> {
  Map<String, dynamic> _profile = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await authController.trainerProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      _message('No se pudo cargar tu perfil: $e');
    }
  }

  String _value(String key) => (_profile[key] ?? '').toString();

  Map<String, bool> get _preferences => Map<String, bool>.from(
      _profile['notification_preferences'] as Map? ?? {});

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _save({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? specialty,
    String? bio,
    Map<String, bool>? preferences,
  }) async {
    setState(() => _saving = true);
    try {
      final saved = await authController.updateTrainerProfile(
        firstName: firstName ?? _value('first_name'),
        lastName: lastName ?? _value('last_name'),
        email: email ?? _value('email'),
        phone: phone ?? _value('phone'),
        specialty: specialty ?? _value('specialty'),
        bio: bio ?? _value('bio'),
        notificationPreferences: preferences ?? _preferences,
      );
      if (mounted) setState(() => _profile = saved);
      _message('Cambios guardados.');
    } catch (e) {
      _message('No se pudieron guardar los cambios: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changeProfilePhoto() async {
    final selected = await _pickOwnProfilePhoto();
    if (selected == null) return;
    setState(() => _saving = true);
    try {
      final saved = await authController.updateOwnProfilePhoto(
          photoData: base64Encode(selected.bytes),
          photoMime: selected.mimeType);
      if (mounted) {
        setState(
            () => _profile['profile_photo_url'] = saved['profile_photo_url']);
      }
      _message('Foto de perfil actualizada.');
    } catch (e) {
      _message('No se pudo guardar la foto: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<ProfilePhotoSelection?> _pickOwnProfilePhoto() async {
    try {
      return await pickProfilePhoto(context);
    } catch (e) {
      _message(e.toString().replaceFirst('FormatException: ', ''));
      return null;
    }
  }

  Future<void> _editPersonal() async {
    final result = await _editProfileFields(context, 'EDITAR NOMBRE',
        ['Nombre', 'Apellidos'], [_value('first_name'), _value('last_name')]);
    if (result == null) return;
    await _save(firstName: result[0], lastName: result[1]);
  }

  Future<void> _editTrainerBio() async {
    final result = await _editProfileFields(
      context,
      'EDITAR BIOGRAFÍA',
      ['Cuéntanos sobre ti'],
      [_value('bio')],
      multiline: const {0},
    );
    if (result == null || !mounted) return;
    await _save(bio: result.first);
  }

  Future<void> _editTrainerContact(String field) async {
    final emailField = field == 'email';
    if (emailField) {
      final changed = await context.push<bool>(Uri(
        path: '/trainer/email',
        queryParameters: {'email': _value('email')},
      ).toString());
      if (changed == true && mounted) await _load();
      return;
    }
    const label = 'Teléfono';
    final oldValue = _value(field);
    final result =
        await _editProfileFields(context, 'EDITAR $label', [label], [oldValue]);
    if (result == null) return;
    await _save(phone: result[0]);
  }

  Future<void> _openProfileEditMenu() async {
    final field = await _chooseProfileField(context, [
      const _ProfileEditOption(
        key: 'photo',
        title: 'Foto de perfil',
        value: 'Elegir una foto nueva',
        icon: Icons.camera_alt_outlined,
      ),
      _ProfileEditOption(
        key: 'name',
        title: 'Nombre',
        value: '${_value('first_name')} ${_value('last_name')}'.trim(),
        icon: Icons.person_outline,
      ),
      _ProfileEditOption(
        key: 'email',
        title: 'Correo electrónico',
        value: _value('email'),
        icon: Icons.mail_outline,
      ),
      _ProfileEditOption(
        key: 'phone',
        title: 'Teléfono',
        value: _value('phone'),
        icon: Icons.phone_outlined,
      ),
      _ProfileEditOption(
        key: 'bio',
        title: 'Biografía',
        value: _value('bio'),
        icon: Icons.notes_outlined,
      ),
    ]);
    if (!mounted || field == null) return;
    switch (field) {
      case 'photo':
        await _changeProfilePhoto();
        return;
      case 'name':
        await _editPersonal();
        return;
      case 'email':
        await _editTrainerContact('email');
        return;
      case 'phone':
        await _editTrainerContact('phone');
        return;
      case 'bio':
        await _editTrainerBio();
        return;
    }
  }

  Future<void> _editSpecialties() async {
    const options = [
      'Fuerza',
      'Hipertrofia',
      'Pérdida de peso',
      'Resistencia',
      'Entrenamiento funcional',
      'Movilidad',
      'Acondicionamiento físico'
    ];
    final selected = _value('specialty')
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet();
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('ELIGE TUS ESPECIALIDADES',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text('Puedes elegir más de una opción.',
                            style: TextStyle(color: AppColors.textMuted)),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final option in options)
                              FilterChip(
                                label: Text(option),
                                selected: selected.contains(option),
                                onSelected: (value) => setSheetState(() {
                                  if (value) {
                                    selected.add(option);
                                  } else {
                                    selected.remove(option);
                                  }
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                            onPressed: () =>
                                Navigator.pop(sheetContext, selected),
                            child: const Text('Guardar especialidades')),
                      ],
                    )),
              )),
    );
    if (result == null) return;
    await _save(specialty: options.where(result.contains).join(', '));
  }

  Future<void> _viewOwnCertification(Map certificate) async {
    try {
      final url = await authController.ownTrainerCertificationDownloadUrl(
        certificationId: certificate['id'].toString(),
      );
      if (!mounted) return;
      await _showCertificationPreview(
        context,
        title: certificate['title']?.toString() ?? 'Certificado',
        url: url,
      );
    } catch (e) {
      _message('No se pudo abrir tu certificado: $e');
    }
  }

  Future<void> _replaceOwnCertification(Map certificate) async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
        allowMultiple: false,
        withData: true,
      );
      if (!mounted || picked == null) return;
      final file = picked.files.single;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        _message('No se pudo leer el archivo seleccionado.');
        return;
      }
      if (bytes.length > 10 * 1024 * 1024) {
        _message('El certificado debe pesar máximo 10 MB.');
        return;
      }
      await authController.replaceOwnTrainerCertification(
        certificationId: certificate['id'].toString(),
        filename: file.name,
        bytes: bytes,
      );
      if (!mounted) return;
      final certifications = List<Map<String, dynamic>>.from(
        (_profile['certifications'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item as Map)),
      );
      final index = certifications.indexWhere(
          (item) => item['id'].toString() == certificate['id'].toString());
      if (index >= 0) {
        certifications[index] = {
          ...certifications[index],
          'title': file.name,
          'verified_at': null,
        };
      }
      setState(() => _profile['certifications'] = certifications);
      _message('Certificado actualizado y enviado para verificación.');
    } catch (e) {
      _message('No se pudo actualizar el certificado: $e');
    }
  }

  Future<void> _changePassword() async {
    if (mounted) context.push('/trainer/password');
  }

  Future<void> _requestOwnDeactivation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Solicitar baja de entrenador'),
        content: const Text(
            'El administrador revisará la solicitud. Si tienes socios asignados, primero tendrá que reasignarlos. Tu cuenta seguirá activa mientras tanto.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enviar solicitud')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await authController.requestTrainerDeactivation();
      _message(
          'Solicitud enviada. El administrador la revisará en Solicitudes.');
    } catch (error) {
      _message('No se pudo solicitar la baja: $error');
    }
  }

  Future<void> _setPushNotifications(bool enabled) async {
    setState(() => _saving = true);
    try {
      if (enabled) {
        await pushNotificationService.enablePushNotifications();
      } else {
        await pushNotificationService.disablePushNotifications();
      }
      if (!mounted) return;
      setState(() => _profile['push_notifications_enabled'] = enabled);
      _message(enabled
          ? 'Notificaciones push activadas en este teléfono.'
          : 'Notificaciones push desactivadas.');
    } catch (e) {
      _message('No se pudieron cambiar las notificaciones: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _preference(String label, String key, bool fallback) {
    final preferences = _preferences;
    return SwitchListTile(
      title: Text(label),
      value: preferences[key] ?? fallback,
      activeThumbColor: AppColors.red,
      onChanged: _saving
          ? null
          : (enabled) {
              final updated = {...preferences, key: enabled};
              setState(() => _profile['notification_preferences'] = updated);
              _save(preferences: updated);
            },
    );
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Ajustes',
      kicker: 'ENTRENADOR · ${_value('first_name').toUpperCase()}',
      items: _trainerNav,
      selected: 4,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              if (_saving) const LinearProgressIndicator(),
              MusklCard(
                  child: Column(children: [
                Row(children: [
                  ProfilePhotoAvatar(
                      image: _value('profile_photo_url').isEmpty
                          ? null
                          : NetworkImage(_value('profile_photo_url')),
                      name: '${_value('first_name')} ${_value('last_name')}',
                      allowEdit: false,
                      onEdit: () {}),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            '${_value('first_name')} ${_value('last_name')}'
                                .trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 17)),
                        Text(_value('email'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                        Text(
                            _value('phone').isEmpty
                                ? 'Sin teléfono'
                                : _value('phone'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                        _profileBioInline(
                          _value('bio'),
                        ),
                      ])),
                  IconButton(
                    tooltip: 'Editar perfil',
                    onPressed: _saving ? null : _openProfileEditMenu,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ]),
              ])),
              MusklCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.fitness_center,
                              color: AppColors.red, size: 20),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ESPECIALIDADES',
                                  style: TextStyle(
                                      fontSize: 12,
                                      letterSpacing: .8,
                                      fontWeight: FontWeight.w900)),
                              SizedBox(height: 3),
                              Text('Áreas en las que te especializas',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _saving ? null : _editSpecialties,
                          icon: const Icon(Icons.tune, size: 17),
                          label: const Text('Editar'),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _value('specialty')
                            .split(',')
                            .map((item) => item.trim())
                            .where((item) => item.isNotEmpty)
                            .map((item) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.red.withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: AppColors.red
                                            .withValues(alpha: .32)),
                                  ),
                                  child: Text(item,
                                      style: TextStyle(
                                          color: AppColors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                ))
                            .toList(),
                      ),
                      if (_value('specialty').trim().isEmpty)
                        Text('Agrega tus áreas de especialidad.',
                            style: TextStyle(color: AppColors.textMuted)),
                    ],
                  )),
              for (final certificate
                  in (_profile['certifications'] as List? ?? []))
                MusklCard(
                    child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.workspace_premium_outlined,
                      color: AppColors.accent),
                  title: Text((certificate as Map)['title'].toString()),
                  subtitle: Text(certificate['verified_at'] == null
                      ? 'Documento registrado · pendiente de verificación'
                      : 'Certificación verificada'),
                  onTap: () => _viewOwnCertification(certificate),
                  trailing: IconButton(
                    tooltip: 'Reemplazar certificado',
                    onPressed: () => _replaceOwnCertification(certificate),
                    icon: const Icon(Icons.upload_file),
                  ),
                )),
              _setting('Cambiar contraseña',
                  'Actualiza tus credenciales de acceso', Icons.lock_outline,
                  onTap: _changePassword),
              _setting(
                  'Avisos del gimnasio',
                  'Consulta los avisos vigentes del gimnasio',
                  Icons.campaign_outlined,
                  onTap: () => context.push('/trainer/announcements')),
              _setting('Notificaciones', 'Elige qué avisos recibir',
                  Icons.notifications_active_outlined,
                  onTap: () => context
                      .push(_notificationsPath(authController.session?.role))),
              _setting('Apariencia y texto', 'Tema y tamaño de letra',
                  Icons.text_fields_outlined,
                  onTap: () => context
                      .push(_accessibilityPath(authController.session?.role))),
              _setting(
                  'Solicitar baja de entrenador',
                  'El administrador debe revisar la solicitud',
                  Icons.person_off_outlined,
                  onTap: _requestOwnDeactivation),
              const SizedBox(height: 14),
              MusklButton(
                  label: 'Cerrar sesión',
                  style: MusklButtonStyle.secondary,
                  onPressed: authController.signOut),
            ]));
}

Future<Map<String, dynamic>?> _routineExerciseValues(BuildContext context) =>
    showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RoutineExerciseValuesSheet(),
    );

class _RoutineExerciseValuesSheet extends StatefulWidget {
  const _RoutineExerciseValuesSheet();

  @override
  State<_RoutineExerciseValuesSheet> createState() =>
      _RoutineExerciseValuesSheetState();
}

class _RoutineExerciseValuesSheetState
    extends State<_RoutineExerciseValuesSheet> {
  static const _repsOptions = [
    '6',
    '8',
    '10',
    '12',
    '15',
    '20',
    '8-12',
    '10-15'
  ];

  final _reps = TextEditingController(text: '8-12');
  final _manualSets = TextEditingController(text: '4');
  final _manualRest = TextEditingController(text: '1:00');
  late final _setsPicker = FixedExtentScrollController(initialItem: 3);
  late final _repsPicker = FixedExtentScrollController(initialItem: 6);
  int _sets = 4;
  Duration _rest = const Duration(minutes: 1);
  bool _useManualRest = false;
  bool _useManualSets = false;
  bool _useManualReps = false;
  String? _error;

  @override
  void dispose() {
    _reps.dispose();
    _manualSets.dispose();
    _manualRest.dispose();
    _setsPicker.dispose();
    _repsPicker.dispose();
    super.dispose();
  }

  void _save() {
    final repsValue = _reps.text.trim();
    final setCount =
        _useManualSets ? int.tryParse(_manualSets.text.trim()) : _sets;
    var restSeconds = _rest.inSeconds;
    if (_useManualRest) {
      final value = _manualRest.text.trim();
      final parts = value.split(':');
      if (parts.length == 2) {
        final minutes = int.tryParse(parts[0]);
        final seconds = int.tryParse(parts[1]);
        if (minutes == null ||
            seconds == null ||
            minutes < 0 ||
            seconds < 0 ||
            seconds > 59) {
          setState(() =>
              _error = 'Escribe el descanso como m:ss, por ejemplo 1:30.');
          return;
        }
        restSeconds = minutes * 60 + seconds;
      } else {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 0) {
          setState(() =>
              _error = 'Escribe el descanso como m:ss, por ejemplo 1:30.');
          return;
        }
        restSeconds = parsed;
      }
    }
    if (setCount == null || setCount < 1 || setCount > 20) {
      setState(() => _error = 'El número de series debe estar entre 1 y 20.');
      return;
    }
    if (repsValue.isEmpty) {
      setState(() => _error = 'Escribe las repeticiones del ejercicio.');
      return;
    }
    if (restSeconds > 3600) {
      setState(() => _error = 'El descanso no puede superar 60 minutos.');
      return;
    }
    Navigator.pop(context, {
      'sets': setCount,
      'reps': repsValue,
      'rest_seconds': restSeconds,
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('CONFIGURAR EJERCICIO',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: Column(children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Series'),
                            IconButton(
                              tooltip: _useManualSets
                                  ? 'Usar selector'
                                  : 'Escribir número',
                              onPressed: () => setState(() {
                                _useManualSets = !_useManualSets;
                                _error = null;
                              }),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                            ),
                          ]),
                      if (_useManualSets)
                        TextField(
                          controller: _manualSets,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                              labelText: 'Series (1–20)',
                              border: OutlineInputBorder()),
                        )
                      else
                        SizedBox(
                          height: 115,
                          child: CupertinoPicker(
                            itemExtent: 38,
                            scrollController: _setsPicker,
                            onSelectedItemChanged: (index) => setState(() {
                              _sets = index + 1;
                              _manualSets.text = '$_sets';
                            }),
                            children: [
                              for (var i = 1; i <= 20; i++)
                                Center(child: Text('$i')),
                            ],
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Repeticiones'),
                            IconButton(
                              tooltip: _useManualReps
                                  ? 'Usar selector'
                                  : 'Escribir repeticiones',
                              onPressed: () => setState(() {
                                _useManualReps = !_useManualReps;
                                _error = null;
                              }),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                            ),
                          ]),
                      if (_useManualReps)
                        SizedBox(
                          height: 62,
                          child: TextField(
                            controller: _reps,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: 'Ej. 8-12',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 115,
                          child: CupertinoPicker(
                            itemExtent: 38,
                            scrollController: _repsPicker,
                            onSelectedItemChanged: (index) => setState(() {
                              _reps.text = _repsOptions[index];
                            }),
                            children: [
                              for (final option in _repsOptions)
                                Center(child: Text(option)),
                            ],
                          ),
                        ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Expanded(child: Text('Descanso · minutos y segundos')),
                  TextButton(
                    onPressed: () => setState(() {
                      _useManualRest = !_useManualRest;
                      _error = null;
                    }),
                    child: Text(_useManualRest ? 'Usar reloj' : 'Escribir'),
                  ),
                ]),
                if (_useManualRest)
                  TextField(
                    controller: _manualRest,
                    keyboardType: TextInputType.text,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'm:ss (ej. 1:30)',
                      border: OutlineInputBorder(),
                    ),
                  )
                else
                  SizedBox(
                    height: 120,
                    child: CupertinoTimerPicker(
                      mode: CupertinoTimerPickerMode.ms,
                      initialTimerDuration: _rest,
                      minuteInterval: 1,
                      secondInterval: 5,
                      onTimerDurationChanged: (value) => setState(() {
                        _rest = value;
                        _manualRest.text =
                            '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';
                      }),
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: AppColors.textAccent)),
                ],
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Guardar ejercicio'),
                ),
              ],
            ),
          ),
        ),
      );
}

Future<List<String>?> _editProfileFields(
  BuildContext context,
  String title,
  List<String> labels,
  List<String> values, {
  Set<int> multiline = const {},
}) =>
    Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) => _ProfileFieldEditorScreen(
          title: title,
          labels: labels,
          values: values,
          multiline: multiline,
        ),
      ),
    );

class _ProfileFieldEditorScreen extends StatefulWidget {
  const _ProfileFieldEditorScreen({
    required this.title,
    required this.labels,
    required this.values,
    required this.multiline,
  });

  final String title;
  final List<String> labels;
  final List<String> values;
  final Set<int> multiline;

  @override
  State<_ProfileFieldEditorScreen> createState() =>
      _ProfileFieldEditorScreenState();
}

class _ProfileFieldEditorScreenState extends State<_ProfileFieldEditorScreen> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.values.length,
      (index) => TextEditingController(text: widget.values[index]),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      _controllers.map((controller) => controller.text.trim()).toList(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            TextButton(
              onPressed: _save,
              child: const Text('Guardar'),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (var index = 0; index < widget.labels.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: MusklCard(
                        child: TextField(
                          controller: _controllers[index],
                          autofocus: index == 0,
                          keyboardType: widget.multiline.contains(index)
                              ? TextInputType.multiline
                              : null,
                          textCapitalization: widget.multiline.contains(index)
                              ? TextCapitalization.sentences
                              : TextCapitalization.words,
                          minLines: widget.multiline.contains(index) ? 5 : 1,
                          maxLines: widget.multiline.contains(index) ? 9 : 1,
                          decoration: InputDecoration(
                            labelText: widget.labels[index],
                            hintText:
                                'Escribe ${widget.labels[index].toLowerCase()}',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  MusklButton(
                    label: 'Guardar cambios',
                    icon: Icons.check,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ProfileEditOption {
  const _ProfileEditOption({
    required this.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String key;
  final String title;
  final String value;
  final IconData icon;
}

Future<String?> _chooseProfileField(
  BuildContext context,
  List<_ProfileEditOption> options,
) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _ProfileEditMenuScreen(options: options),
      ),
    );

class _ProfileEditMenuScreen extends StatelessWidget {
  const _ProfileEditMenuScreen({required this.options});

  final List<_ProfileEditOption> options;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Editar perfil')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
                    child: Text(
                      'Elige qué dato quieres cambiar.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                  for (final option in options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MusklCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(option.icon, color: AppColors.accent),
                          title: Text(option.title),
                          subtitle: Text(
                            option.value.trim().isEmpty
                                ? 'Sin información'
                                : option.value,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).pop(option.key),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

Future<List<String>?> _editFields(BuildContext context, String title,
        List<String> labels, List<String> values,
        {bool obscure = false,
        bool trim = true,
        Set<int> multiline = const {}}) =>
    showDialog<List<String>>(
      context: context,
      builder: (_) => _EditFieldsDialog(
        title: title,
        labels: labels,
        values: values,
        obscure: obscure,
        trim: trim,
        multiline: multiline,
      ),
    );

class _EditFieldsDialog extends StatefulWidget {
  const _EditFieldsDialog({
    required this.title,
    required this.labels,
    required this.values,
    required this.obscure,
    required this.trim,
    required this.multiline,
  });

  final String title;
  final List<String> labels;
  final List<String> values;
  final bool obscure;
  final bool trim;
  final Set<int> multiline;

  @override
  State<_EditFieldsDialog> createState() => _EditFieldsDialogState();
}

class _EditFieldsDialogState extends State<_EditFieldsDialog> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.values.length,
      (index) => TextEditingController(text: widget.values[index]),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _controllers[i],
                    obscureText: widget.obscure,
                    keyboardType: widget.multiline.contains(i)
                        ? TextInputType.multiline
                        : null,
                    textCapitalization: widget.multiline.contains(i)
                        ? TextCapitalization.sentences
                        : TextCapitalization.words,
                    minLines: widget.multiline.contains(i) ? 3 : 1,
                    maxLines: widget.multiline.contains(i) ? 6 : 1,
                    decoration: InputDecoration(
                      labelText: widget.labels[i],
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.surfaceHigh),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.surfaceHigh),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.red, width: 1.5),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              _controllers
                  .map((controller) =>
                      widget.trim ? controller.text.trim() : controller.text)
                  .toList(),
            ),
            child: const Text('Guardar'),
          ),
        ],
      );
}

Widget _setting(String title, String subtitle, IconData icon,
        {VoidCallback? onTap}) =>
    MusklCard(
        child: ListTile(
            onTap: onTap,
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: AppColors.accent),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right)));

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key, required this.currentEmail});

  final String currentEmail;

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _newEmail = TextEditingController();
  final _code = TextEditingController();
  final _currentPassword = TextEditingController();
  int _furthestStep = 0;
  bool _loading = false;
  String? _error;
  String? _deliveryMessage;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (_tabs.index > _furthestStep) _tabs.index = _furthestStep;
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _newEmail.dispose();
    _code.dispose();
    _currentPassword.dispose();
    super.dispose();
  }

  String _readableError(Object error) => error is AuthException
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');

  Future<void> _continue() async {
    setState(() => _error = null);
    if (_tabs.index == 0) {
      final email = _newEmail.text.trim();
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        setState(() => _error = 'Escribe un correo electrónico válido.');
        return;
      }
      if (email.toLowerCase() == widget.currentEmail.toLowerCase()) {
        setState(() => _error = 'Ese ya es el correo de tu cuenta.');
        return;
      }
      setState(() => _loading = true);
      try {
        await authController.requestEmailChangeCode(newEmail: email);
        if (!mounted) return;
        setState(() {
          _deliveryMessage = 'Enviamos un código de 6 dígitos a $email.';
          _furthestStep = 1;
          _tabs.animateTo(1);
        });
      } catch (error) {
        if (mounted) setState(() => _error = _readableError(error));
      } finally {
        if (mounted) setState(() => _loading = false);
      }
      return;
    }

    if (_tabs.index == 1) {
      if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
        setState(() => _error = 'Escribe el código de seguridad de 6 dígitos.');
        return;
      }
      setState(() {
        _furthestStep = 2;
        _tabs.animateTo(2);
      });
      return;
    }

    if (_currentPassword.text.isEmpty) {
      setState(() => _error = 'Escribe tu contraseña actual.');
      return;
    }
    setState(() => _loading = true);
    try {
      await authController.confirmEmailChange(
        currentPassword: _currentPassword.text,
        code: _code.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Correo verificado y actualizado.')));
      context.pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = _readableError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _emailStep() => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Elige tu nuevo correo',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Correo actual: ${widget.currentEmail}'),
            const SizedBox(height: 20),
            TextField(
              controller: _newEmail,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Nuevo correo electrónico',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      );

  Widget _codeStep() => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Verifica tu nuevo correo',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(_deliveryMessage ?? 'Escribe el código que enviamos.'),
            const SizedBox(height: 20),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Código de 6 dígitos',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ],
        ),
      );

  Widget _passwordStep() => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Confirma tu identidad',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
                'Para proteger tu cuenta, confirma el cambio con tu contraseña actual.'),
            const SizedBox(height: 20),
            TextField(
              controller: _currentPassword,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña actual',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final step = _tabs.index;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar correo'),
        bottom: TabBar(
          controller: _tabs,
          onTap: (index) {
            if (index > _furthestStep) _tabs.animateTo(_furthestStep);
          },
          tabs: const [
            Tab(text: 'Nuevo', icon: Icon(Icons.mail_outline)),
            Tab(text: 'Código', icon: Icon(Icons.verified_user_outlined)),
            Tab(text: 'Confirmar', icon: Icon(Icons.lock_outline)),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('PASO ${step + 1} DE 3',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.red,
                            fontWeight: FontWeight.bold,
                          )),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [_emailStep(), _codeStep(), _passwordStep()],
                    ),
                  ),
                  if (_error != null) ...[
                    Text(_error!,
                        style: TextStyle(color: AppColors.textAccent)),
                    const SizedBox(height: 12),
                  ],
                  MusklButton(
                    label: _loading
                        ? 'Procesando...'
                        : step == 0
                            ? 'Enviar código'
                            : step == 1
                                ? 'Continuar'
                                : 'Verificar y cambiar correo',
                    loading: _loading,
                    onPressed: _loading ? null : _continue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _currentPassword = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();
  int _furthestStep = 0;
  bool _loading = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmation = false;
  String? _error;
  String? _deliveryMessage;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (_tabs.index > _furthestStep) _tabs.index = _furthestStep;
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _currentPassword.dispose();
    _code.dispose();
    _newPassword.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    setState(() => _error = null);
    if (_tabs.index == 0) {
      if (_currentPassword.text.isEmpty) {
        setState(() => _error = 'Escribe tu contraseña actual.');
        return;
      }
      setState(() => _loading = true);
      try {
        final channel = await authController.sendPasswordChangeCode(
            currentPassword: _currentPassword.text);
        if (!mounted) return;
        setState(() {
          _deliveryMessage = channel == 'development'
              ? 'Código de prueba generado; revisa la consola del API.'
              : 'Enviamos un código de seguridad al correo vinculado.';
          _furthestStep = 1;
          _tabs.animateTo(1);
        });
      } catch (error) {
        if (mounted) {
          setState(() => _error =
              'No se pudo validar la contraseña actual. ${_readableError(error)}');
        }
      } finally {
        if (mounted) setState(() => _loading = false);
      }
      return;
    }
    if (_tabs.index == 1) {
      if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
        setState(() => _error = 'Escribe el código de seguridad de 6 dígitos.');
        return;
      }
      setState(() => _loading = true);
      try {
        await authController.verifyPasswordChangeCode(
            currentPassword: _currentPassword.text, code: _code.text.trim());
        if (!mounted) return;
        setState(() {
          _furthestStep = 2;
          _tabs.animateTo(2);
        });
      } catch (error) {
        if (mounted) setState(() => _error = _readableError(error));
      } finally {
        if (mounted) setState(() => _loading = false);
      }
      return;
    }
    if (!isStrongPassword(_newPassword.text)) {
      setState(() => _error =
          'Usa al menos 8 caracteres con mayúscula, minúscula, número y carácter especial.');
      return;
    }
    if (_newPassword.text != _confirmation.text) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }
    setState(() => _loading = true);
    try {
      await authController.changePassword(
          currentPassword: _currentPassword.text,
          newPassword: _newPassword.text,
          code: _code.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Contraseña actualizada. Las demás sesiones se cerraron.')));
      context.pop();
    } catch (error) {
      if (mounted) {
        setState(() => _error =
            'No se pudo cambiar la contraseña. ${_readableError(error)}');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _readableError(Object error) => error is AuthException
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');

  @override
  Widget build(BuildContext context) {
    final step = _tabs.index;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar contraseña'),
        bottom: TabBar(
          controller: _tabs,
          onTap: (index) {
            if (index > _furthestStep) _tabs.animateTo(_furthestStep);
          },
          tabs: const [
            Tab(text: 'Actual', icon: Icon(Icons.lock_outline)),
            Tab(text: 'Código', icon: Icon(Icons.verified_user_outlined)),
            Tab(text: 'Nueva', icon: Icon(Icons.password_outlined)),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('PASO ${step + 1} DE 3',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.red,
                            fontWeight: FontWeight.bold,
                          )),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _passwordStep(
                          title: 'Confirma tu contraseña actual',
                          description:
                              'La verificaremos antes de enviar el código de seguridad.',
                          controller: _currentPassword,
                          label: 'Contraseña actual',
                          visible: _showCurrentPassword,
                          onVisibilityChanged: (visible) =>
                              setState(() => _showCurrentPassword = visible),
                        ),
                        _passwordStep(
                          title: 'Verifica tu identidad',
                          description: _deliveryMessage ??
                              'Escribe el código enviado a tu correo.',
                          controller: _code,
                          label: 'Código de 6 dígitos',
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                        ),
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Elige una contraseña nueva',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 8),
                              const Text(
                                  'Debe incluir mayúscula, minúscula, número y carácter especial.'),
                              const SizedBox(height: 24),
                              _passwordField(_newPassword, 'Nueva contraseña',
                                  visible: _showNewPassword,
                                  onVisibilityChanged: (visible) => setState(
                                      () => _showNewPassword = visible),
                                  onChanged: (_) => setState(() {})),
                              const SizedBox(height: 12),
                              PasswordStrength(password: _newPassword.text),
                              const SizedBox(height: 20),
                              _passwordField(
                                  _confirmation, 'Confirmar contraseña',
                                  visible: _showConfirmation,
                                  onVisibilityChanged: (visible) => setState(
                                      () => _showConfirmation = visible),
                                  onChanged: (_) => setState(() {})),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    Text(_error!,
                        style: TextStyle(color: AppColors.textAccent)),
                    const SizedBox(height: 12),
                  ],
                  MusklButton(
                    label: _loading
                        ? 'Procesando...'
                        : step == 2
                            ? 'Guardar contraseña'
                            : 'Continuar',
                    loading: _loading,
                    onPressed: _loading ? null : _continue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordStep({
    required String title,
    required String description,
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int? maxLength,
    bool visible = false,
    ValueChanged<bool>? onVisibilityChanged,
  }) =>
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(description),
            const SizedBox(height: 24),
            _passwordField(controller, label,
                keyboardType: keyboardType,
                maxLength: maxLength,
                visible: visible,
                onVisibilityChanged: onVisibilityChanged),
          ],
        ),
      );

  Widget _passwordField(TextEditingController controller, String label,
          {TextInputType? keyboardType,
          int? maxLength,
          bool visible = false,
          ValueChanged<bool>? onVisibilityChanged,
          ValueChanged<String>? onChanged}) =>
      TextField(
        controller: controller,
        obscureText: keyboardType != TextInputType.number && !visible,
        keyboardType: keyboardType,
        maxLength: maxLength,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          counterText: maxLength == null ? null : '',
          suffixIcon: keyboardType == TextInputType.number
              ? null
              : IconButton(
                  tooltip:
                      visible ? 'Ocultar contraseña' : 'Mostrar contraseña',
                  onPressed: onVisibilityChanged == null
                      ? null
                      : () => onVisibilityChanged(!visible),
                  icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
                ),
        ),
      );
}

class _SwitchSetting extends StatelessWidget {
  const _SwitchSetting(
      {required this.label,
      required this.value,
      required this.onChanged,
      this.enabled = true});
  final String label;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
        title: Text(label),
        value: value,
        onChanged: enabled ? onChanged : null,
        activeThumbColor: AppColors.red,
      );
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<Map<String, dynamic>> _stats;

  @override
  void initState() {
    super.initState();
    _stats = authController.adminDashboard();
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
        title: 'Panel admin',
        kicker: 'MUSKL GYM · VISTA GLOBAL',
        items: _adminNav,
        selected: 0,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _stats,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text('No se pudo cargar el resumen: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            }
            final stats = snapshot.data ?? {};
            final week = (stats['attendance_week'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final maxAttendance = week.fold<int>(
                1,
                (m, day) => (day['total'] as num).toInt() > m
                    ? (day['total'] as num).toInt()
                    : m);
            final pendingStaff =
                (stats['pending_requests'] as num? ?? 0).toInt();
            final pendingAdminDeactivations =
                (stats['pending_admin_deactivation_requests'] as num? ?? 0)
                    .toInt();
            final pendingTrainerDeactivations =
                (stats['pending_trainer_deactivation_requests'] as num? ?? 0)
                    .toInt();
            final pending = pendingStaff +
                pendingAdminDeactivations +
                pendingTrainerDeactivations;
            final overdueMembers =
                (stats['overdue_memberships'] as num? ?? 0).toInt();
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pending > 0)
                    InkWell(
                      onTap: () => context.push(pendingAdminDeactivations > 0
                          ? '/admin/requests?section=admin'
                          : pendingTrainerDeactivations > 0
                              ? '/admin/requests?section=trainer'
                              : '/admin/requests'),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: const Color(0xFF2B161B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF73313B))),
                        child: Row(children: [
                          CircleAvatar(
                              backgroundColor: AppColors.accent,
                              child: Icon(Icons.person_add_alt,
                                  color: AppColors.bgDeep)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text('$pending SOLICITUDES PENDIENTES',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900))),
                          Icon(Icons.chevron_right, color: AppColors.accent),
                        ]),
                      ),
                    ),
                  _section('Resumen del gimnasio'),
                  Row(children: [
                    _metric('${stats['clients'] ?? 0}', 'Socios',
                        color: AppColors.bgDeep, background: AppColors.red),
                    const SizedBox(width: 8),
                    _metric('${stats['trainers'] ?? 0}', 'Entrenadores'),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    _metric('${stats['routines'] ?? 0}', 'Rutinas activas'),
                    const SizedBox(width: 8),
                    _metric(
                        '${stats['attendance_today'] ?? 0}', 'Asistencias hoy'),
                  ]),
                  if (overdueMembers > 0) ...[
                    const SizedBox(height: 9),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.go('/admin/users?filter=Vencidos'),
                      child: MusklCard(
                        selected: true,
                        child: Row(children: [
                          const Icon(Icons.event_busy_outlined,
                              color: AppColors.red),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$overdueMembers socios con membresía vencida · revisar en Usuarios',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ]),
                      ),
                    ),
                  ],
                  _section('Asistencia · últimos 7 días'),
                  MusklCard(
                      child: SizedBox(
                          height: 115,
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                for (final day in week)
                                  Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                            width: 21,
                                            height: ((day['total'] as num)
                                                        .toDouble() /
                                                    maxAttendance *
                                                    90)
                                                .clamp(5, 90),
                                            decoration: BoxDecoration(
                                                color: AppColors.red,
                                                borderRadius:
                                                    BorderRadius.circular(5))),
                                        const SizedBox(height: 5),
                                        Text(
                                            day['date'].toString().substring(8),
                                            style:
                                                const TextStyle(fontSize: 10)),
                                      ]),
                              ]))),
                  _section('Accesos rápidos'),
                  _record('Usuarios', 'Socios, entrenadores y administradores',
                      icon: Icons.people,
                      onTap: () => context.go('/admin/users')),
                  _record('Solicitudes', 'Aprobar o rechazar cuentas',
                      icon: Icons.fact_check_outlined,
                      badge: pending == 0 ? null : '$pending',
                      onTap: () => context.go('/admin/requests')),
                  _record('Membresías y pases',
                      'Vencimientos y beneficios de cortesía',
                      icon: Icons.card_giftcard_outlined,
                      onTap: () => context.push('/admin/benefits')),
                ]);
          },
        ),
      );
}

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key, this.initialFilter = 'Todos'});
  final String initialFilter;
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late String filter;
  String search = '';
  late Future<List<Map<String, dynamic>>> _users;

  @override
  void initState() {
    super.initState();
    filter = const {'Todos', 'Socios', 'Entrenadores', 'Vencidos', 'Baja'}
            .contains(widget.initialFilter)
        ? widget.initialFilter
        : 'Todos';
    _reload();
  }

  void _reload() {
    final role = filter == 'Socios'
        ? 'client'
        : filter == 'Entrenadores'
            ? 'trainer'
            : filter == 'Vencidos'
                ? 'client'
                : null;
    final status = filter == 'Baja' ? 'deactivated' : null;
    _users =
        authController.adminUsers(search: search, role: role, status: status);
  }

  Widget _userRecord(Map<String, dynamic> user) {
    final role = user['role']?.toString().toLowerCase();
    final status = user['status']?.toString().toLowerCase();
    final expiry = (user['membership_ends_on'] ?? '').toString();
    final membershipLabel = role == 'client' && expiry.isNotEmpty
        ? ' · ${user['membership_overdue'] == true ? 'VENCIDO · ' : ''}${user['membership_plan'] ?? 'Membresía'} · vence $expiry'
        : '';
    return _record(
      '${user['first_name']} ${user['last_name']}',
      '${role == 'client' ? 'Socio' : role == 'trainer' ? 'Entrenador' : 'Admin'} · ${status == 'deactivated' ? 'Baja' : status == 'pending' ? 'En revisión' : status == 'rejected' ? 'Rechazado' : 'Activo'}${user['member_number'] == null ? '' : ' · ${user['member_number']}'}$membershipLabel',
      icon: Icons.person_outline,
      onTap: () async {
        final changed = await context
            .push<bool>(Uri(path: '/admin/member', queryParameters: {
          'id': user['id'].toString(),
          'member': (user['member_number'] ?? '').toString(),
          'name': '${user['first_name']} ${user['last_name']}',
          'role': role ?? '',
          'email': (user['email'] ?? '').toString(),
          'phone': (user['phone'] ?? '').toString(),
          'plan': (user['membership_plan'] ?? '').toString(),
          'membership_ends_on': (user['membership_ends_on'] ?? '').toString(),
          'status': status ?? '',
          'deactivated_by': (user['deactivated_by'] ?? '').toString(),
          'trainer_id': (user['trainer_id'] ?? '').toString(),
          'trainer_name': (user['trainer_name'] ?? '').toString(),
          'trainer_reassignment_required':
              user['trainer_reassignment_required'] == true ? 'true' : 'false',
          'reactivation_until': user['reactivation_until']?.toString() ?? '',
          'profile_photo_url': (user['profile_photo_url'] ?? '').toString(),
        }).toString());
        if (changed == true && mounted) setState(_reload);
      },
    );
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Usuarios',
      items: _adminNav,
      selected: 1,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _SearchField(
            hint: 'Buscar por nombre o correo',
            onChanged: (v) => setState(() {
                  search = v;
                  _reload();
                })),
        Wrap(
            spacing: 6,
            children: ['Todos', 'Socios', 'Entrenadores', 'Vencidos', 'Baja']
                .map((v) => ChoiceChip(
                    label: Text(v),
                    selected: filter == v,
                    onSelected: (_) => setState(() {
                          filter = v;
                          _reload();
                        })))
                .toList()),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _users,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError) {
              return Text(
                  'No se pudieron cargar los usuarios: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            }
            final loadedRows = snapshot.data ?? [];
            final rows = filter == 'Vencidos'
                ? loadedRows
                    .where((user) =>
                        user['membership_overdue'] == true &&
                        user['status'] != 'deactivated')
                    .toList()
                : loadedRows;
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _section(filter == 'Vencidos'
                      ? '${rows.length} socios con membresía vencida'
                      : '${rows.length} usuarios'),
                  if (rows.isEmpty)
                    const Text('No hay usuarios que coincidan.'),
                  for (final user in rows) _userRecord(user),
                ]);
          },
        ),
      ]));
}

class AdminRoutinesScreen extends StatefulWidget {
  const AdminRoutinesScreen({super.key});
  @override
  State<AdminRoutinesScreen> createState() => _AdminRoutinesScreenState();
}

class _AdminRoutinesScreenState extends State<AdminRoutinesScreen> {
  String filter = 'Todas';
  String search = '';
  late Future<List<Map<String, dynamic>>> _routines;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _routines = authController.adminRoutines(
      search: search, goal: filter == 'Todas' ? null : filter);

  Future<void> _deleteRoutine(Map<String, dynamic> routine) async {
    final assigned = (routine['assigned_clients'] as num?)?.toInt() ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar rutina'),
        content: Text(assigned == 0
            ? 'La rutina dejará de aparecer en el catálogo. Sus fases e historial se conservarán.'
            : 'Hay $assigned socios con esta rutina. Se les quitará la rutina activa y se conservará su historial. La rutina dejará de aparecer en el catálogo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await authController.deleteAdminRoutine(
          routineId: routine['id'].toString());
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rutina eliminada del catálogo.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo eliminar la rutina: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Rutinas',
      items: _adminNav,
      selected: 2,
      showAppBar: false,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _routines,
        builder: (context, snapshot) {
          final rows = snapshot.data ?? [];
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _routineListHeader(
                    context: context,
                    count: snapshot.connectionState == ConnectionState.waiting
                        ? 'CARGANDO'
                        : '${rows.length} ACTIVAS',
                    title: 'Rutinas',
                    createRoute: '/admin/routine/new'),
                _SearchField(
                    hint: 'Buscar rutina',
                    onChanged: (v) => setState(() {
                          search = v;
                          _reload();
                        })),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final option in [
                      'Todas',
                      'Bajar de peso',
                      'Masa muscular',
                      'Resistencia',
                      'Fuerza'
                    ]) ...[
                      FilterChip(
                        label: Text(option),
                        selected: filter == option,
                        onSelected: (_) => setState(() {
                          filter = option;
                          _reload();
                        }),
                      ),
                      const SizedBox(width: 5),
                    ],
                  ]),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  Text('No se pudieron cargar las rutinas: ${snapshot.error}',
                      style: TextStyle(color: AppColors.textAccent))
                else if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text('No hay rutinas registradas.'),
                  )
                else
                  for (final routine in rows)
                    _routineVisualCard(
                      name: routine['name'].toString(),
                      goal: routine['goal'].toString(),
                      days: routine['days_per_week'] ?? '—',
                      clients: routine['assigned_clients'] ?? 0,
                      onTap: () => context
                          .push(Uri(path: '/admin/routine', queryParameters: {
                        'id': routine['id'].toString(),
                        'name': routine['name'].toString(),
                      }).toString()),
                      action: PopupMenuButton<String>(
                        tooltip: 'Acciones de rutina',
                        padding: EdgeInsets.zero,
                        iconSize: 17,
                        icon: Icon(Icons.more_vert, color: AppColors.white),
                        onSelected: (action) {
                          if (action == 'open') {
                            context.push(
                                Uri(path: '/admin/routine', queryParameters: {
                              'id': routine['id'].toString(),
                              'name': routine['name'].toString(),
                            }).toString());
                          } else if (action == 'delete') {
                            _deleteRoutine(routine);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                              value: 'open', child: Text('Abrir rutina')),
                          PopupMenuItem(
                              value: 'delete', child: Text('Eliminar rutina')),
                        ],
                      ),
                    ),
              ]);
        },
      ));
}

class AdminRoutineDetailScreen extends StatefulWidget {
  const AdminRoutineDetailScreen(
      {super.key, this.name = 'Rutina', required this.routineId});
  final String name;
  final String routineId;
  @override
  State<AdminRoutineDetailScreen> createState() =>
      _AdminRoutineDetailScreenState();
}

class _AdminRoutineDetailScreenState extends State<AdminRoutineDetailScreen> {
  late Future<Map<String, dynamic>> _routine;

  @override
  void initState() {
    super.initState();
    _routine = authController.adminRoutine(routineId: widget.routineId);
  }

  Future<void> _deleteRoutine() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar rutina'),
        content: const Text(
            'La rutina dejará de aparecer en el catálogo y se cerrarán sus asignaciones activas. El historial de entrenamiento se conservará.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await authController.deleteAdminRoutine(routineId: widget.routineId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rutina eliminada del catálogo.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo eliminar la rutina: $error')));
      }
    }
  }

  Future<void> _assignToClient(Map<String, dynamic> phase) async {
    try {
      final clients =
          await authController.adminUsers(role: 'client', status: 'active');
      if (!mounted) return;
      if (clients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No hay socios activos para asignar.')));
        return;
      }
      final client = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(title: Text('ASIGNAR O CAMBIAR RUTINA')),
              for (final item in clients)
                ListTile(
                  title: Text('${item['first_name']} ${item['last_name']}'),
                  subtitle: Text(
                    (item['routine_name'] ?? '').toString().trim().isEmpty
                        ? 'Socio ${item['member_number'] ?? ''} · Sin rutina actual'
                        : 'Socio ${item['member_number'] ?? ''} · Rutina actual: ${item['routine_name']}',
                  ),
                  onTap: () => Navigator.pop(context, item),
                ),
            ],
          ),
        ),
      );
      if (client == null || !mounted) return;
      await authController.assignAdminRoutine(
          routineId: widget.routineId,
          phaseId: phase['id'].toString(),
          clientId: client['id'].toString());
      if (!mounted) return;
      setState(() =>
          _routine = authController.adminRoutine(routineId: widget.routineId));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Rutina asignada a ${client['first_name']}. Su rutina anterior quedó en el historial.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo asignar la rutina: $error')));
      }
    }
  }

  Future<void> _publishPhase(Map<String, dynamic> phase) async {
    try {
      await authController.publishAdminPhase(
        routineId: widget.routineId,
        phaseId: phase['id'].toString(),
      );
      if (!mounted) return;
      setState(() =>
          _routine = authController.adminRoutine(routineId: widget.routineId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fase publicada para asignar.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo publicar la fase: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Detalle de rutina',
      items: _adminNav,
      selected: 2,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _routine,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Text('No se pudo cargar la rutina: ${snapshot.error}',
                style: TextStyle(color: AppColors.textAccent));
          }
          final data = snapshot.data ?? {};
          final phases = (data['phases'] as List? ?? [])
              .map((phase) => Map<String, dynamic>.from(phase as Map))
              .toList();
          final clients = (data['clients'] as List? ?? [])
              .map((client) => Map<String, dynamic>.from(client as Map));
          final exercises = (data['exercises'] as List? ?? [])
              .map((exercise) => Map<String, dynamic>.from(exercise as Map));
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MusklCard(
                    selected: true,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              (data['name'] ?? widget.name)
                                  .toString()
                                  .toUpperCase(),
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w900)),
                          Text(
                              '${data['goal']} · ${data['days_per_week']} días por semana'),
                          const SizedBox(height: 8),
                          Text(
                              'Responsable: ${data['trainer_name']} · ${clients.length} socios asignados',
                              style: TextStyle(color: AppColors.textMuted))
                        ])),
                _section('Fases'),
                for (final phase in phases)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MusklCard(
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        title: Text(
                            '${phase['name']} · Fase ${phase['phase_number']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                        subtitle: Text(
                            '${phase['status'] == 'published' ? 'Publicada' : 'Borrador'} · ${phase['duration_weeks']} semanas · ${phase['exercise_count']} ejercicios'),
                        children: [
                          for (var day = 1; day <= 7; day++)
                            if (exercises.any((exercise) =>
                                exercise['phase_number'] ==
                                    phase['phase_number'] &&
                                (exercise['day_number'] as num).toInt() == day))
                              ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: Text(_weekDays[day - 1]),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        final tileWidth =
                                            (constraints.maxWidth - 10) / 2;
                                        return Wrap(
                                          spacing: 10,
                                          runSpacing: 10,
                                          children: [
                                            for (final exercise
                                                in exercises.where((exercise) =>
                                                    exercise['phase_number'] ==
                                                        phase['phase_number'] &&
                                                    (exercise['day_number']
                                                                as num)
                                                            .toInt() ==
                                                        day))
                                              SizedBox(
                                                width: tileWidth,
                                                child: MusklCard(
                                                  padding:
                                                      const EdgeInsets.all(9),
                                                  onTap: () =>
                                                      openExercisePreview(
                                                          context, exercise),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      _exerciseThumbnail(
                                                          exercise,
                                                          height: 100),
                                                      const SizedBox(height: 7),
                                                      Text(
                                                          exercise['name']
                                                              .toString(),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: const TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800)),
                                                      const SizedBox(height: 5),
                                                      Text(
                                                          '${exercise['sets']} series · ${exercise['reps']} reps · ${exercise['rest_seconds']}s',
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                              color: AppColors
                                                                  .textMuted,
                                                              fontSize: 10)),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final changed = await context.push<bool>(Uri(
                                    path: '/admin/phase/new',
                                    queryParameters: {
                                      'routine_id': widget.routineId,
                                      'phase_id': phase['id'].toString(),
                                    },
                                  ).toString());
                                  if (changed == true && mounted) {
                                    setState(() => _routine =
                                        authController.adminRoutine(
                                            routineId: widget.routineId));
                                  }
                                },
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Editar fase'),
                              ),
                              if (phase['status'] != 'published')
                                OutlinedButton.icon(
                                  onPressed: () => _publishPhase(phase),
                                  icon: const Icon(Icons.publish),
                                  label: const Text('Publicar'),
                                ),
                              if (phase['status'] == 'published')
                                OutlinedButton.icon(
                                  onPressed: () => _assignToClient(phase),
                                  icon: const Icon(Icons.person_add_alt_1),
                                  label: const Text('Asignar a socio'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                if (phases.isNotEmpty && phases.last['status'] == 'published')
                  OutlinedButton.icon(
                    onPressed: () => context.push(Uri(
                      path: '/admin/phase/new',
                      queryParameters: {'routine_id': widget.routineId},
                    ).toString()),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear siguiente fase'),
                  ),
                _section('Clientes asignados'),
                for (final client in clients)
                  _record('${client['first_name']} ${client['last_name']}',
                      'Socio ${client['member_number']}'),
                if (clients.isEmpty) const Text('Sin clientes asignados.'),
                const SizedBox(height: 18),
                MusklButton(
                  label: 'Eliminar rutina',
                  icon: Icons.delete_outline,
                  style: MusklButtonStyle.secondary,
                  onPressed: _deleteRoutine,
                ),
              ]);
        },
      ));
}

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _invites = [];
  List<Map<String, dynamic>> _admins = [];
  bool _newRequestNotifications = true;
  bool _accountDeletionNotifications = true;
  bool _pushNotificationsEnabled = false;
  bool _savingPreferences = false;
  Map<String, dynamic> _ownProfile = {};
  bool _savingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadGym();
    _loadAdminOptions();
    _loadAdminPreferences();
    _loadOwnProfile();
  }

  Future<void> _loadOwnProfile() async {
    try {
      final profile = await authController.ownProfile();
      if (mounted) {
        setState(() {
          _ownProfile = profile;
          _pushNotificationsEnabled =
              profile['push_notifications_enabled'] == true;
        });
      }
    } catch (e) {
      if (mounted) _showLocalMessage('No se pudo cargar el perfil: $e');
    }
  }

  Future<void> _changeAdminPhoto() async {
    ProfilePhotoSelection? selected;
    try {
      selected = await pickProfilePhoto(context);
    } catch (e) {
      _showLocalMessage(e.toString().replaceFirst('FormatException: ', ''));
      return;
    }
    if (!mounted || selected == null) return;
    setState(() => _savingPhoto = true);
    try {
      final saved = await authController.updateOwnProfilePhoto(
          photoData: base64Encode(selected.bytes),
          photoMime: selected.mimeType);
      if (mounted) setState(() => _ownProfile = saved);
      _showLocalMessage('Foto de perfil actualizada.');
    } catch (e) {
      _showLocalMessage('No se pudo guardar la foto: $e');
    } finally {
      if (mounted) setState(() => _savingPhoto = false);
    }
  }

  Future<void> _editAdminProfile() async {
    final values = await _editProfileFields(context, 'DATOS PERSONALES', [
      'Nombre',
      'Apellidos',
    ], [
      (_ownProfile['first_name'] ?? '').toString(),
      (_ownProfile['last_name'] ?? '').toString(),
    ]);
    if (!mounted || values == null) return;
    try {
      final profile = await authController.updateOwnProfile(
          firstName: values[0],
          lastName: values[1],
          phone: (_ownProfile['phone'] ?? '').toString(),
          bio: (_ownProfile['bio'] ?? '').toString());
      if (mounted) {
        setState(() => _ownProfile = {
              ...profile,
              'profile_photo_url': _ownProfile['profile_photo_url']
            });
        _showLocalMessage('Perfil actualizado.');
      }
    } catch (e) {
      _showLocalMessage('No se pudo actualizar el perfil: $e');
    }
  }

  Future<void> _editAdminBio() async {
    final values = await _editProfileFields(
      context,
      'EDITAR BIOGRAFÍA',
      ['Cuéntanos sobre ti'],
      [(_ownProfile['bio'] ?? '').toString()],
      multiline: const {0},
    );
    if (!mounted || values == null) return;
    try {
      final profile = await authController.updateOwnProfile(
        firstName: (_ownProfile['first_name'] ?? '').toString(),
        lastName: (_ownProfile['last_name'] ?? '').toString(),
        phone: (_ownProfile['phone'] ?? '').toString(),
        bio: values.first,
      );
      if (mounted) setState(() => _ownProfile = profile);
      _showLocalMessage('Biografía actualizada.');
    } catch (e) {
      _showLocalMessage('No se pudo actualizar la biografía: $e');
    }
  }

  Future<void> _editAdminPhone() async {
    final values = await _editProfileFields(
      context,
      'EDITAR TELÉFONO',
      ['Teléfono'],
      [(_ownProfile['phone'] ?? '').toString()],
    );
    if (!mounted || values == null) return;
    try {
      final profile = await authController.updateOwnProfile(
        firstName: (_ownProfile['first_name'] ?? '').toString(),
        lastName: (_ownProfile['last_name'] ?? '').toString(),
        phone: values.first,
        bio: (_ownProfile['bio'] ?? '').toString(),
      );
      if (mounted) setState(() => _ownProfile = profile);
      _showLocalMessage('Teléfono actualizado.');
    } catch (e) {
      _showLocalMessage('No se pudo actualizar el teléfono: $e');
    }
  }

  Future<void> _openProfileEditMenu() async {
    final field = await _chooseProfileField(context, [
      const _ProfileEditOption(
        key: 'photo',
        title: 'Foto de perfil',
        value: 'Elegir una foto nueva',
        icon: Icons.camera_alt_outlined,
      ),
      _ProfileEditOption(
        key: 'name',
        title: 'Nombre',
        value:
            '${_ownProfile['first_name'] ?? ''} ${_ownProfile['last_name'] ?? ''}'
                .trim(),
        icon: Icons.person_outline,
      ),
      _ProfileEditOption(
        key: 'email',
        title: 'Correo electrónico',
        value: (_ownProfile['email'] ?? '').toString(),
        icon: Icons.mail_outline,
      ),
      _ProfileEditOption(
        key: 'phone',
        title: 'Teléfono',
        value: (_ownProfile['phone'] ?? '').toString(),
        icon: Icons.phone_outlined,
      ),
      _ProfileEditOption(
        key: 'bio',
        title: 'Biografía',
        value: (_ownProfile['bio'] ?? '').toString(),
        icon: Icons.notes_outlined,
      ),
    ]);
    if (!mounted || field == null) return;
    switch (field) {
      case 'photo':
        await _changeAdminPhoto();
        return;
      case 'name':
        await _editAdminProfile();
        return;
      case 'email':
        await _changeAdminEmail();
        return;
      case 'phone':
        await _editAdminPhone();
        return;
      case 'bio':
        await _editAdminBio();
        return;
    }
  }

  Future<void> _changeAdminEmail() async {
    final changed = await context.push<bool>(Uri(
      path: '/admin/email',
      queryParameters: {'email': (_ownProfile['email'] ?? '').toString()},
    ).toString());
    if (changed == true && mounted) await _loadOwnProfile();
  }

  Future<void> _loadAdminPreferences() async {
    try {
      final preferences = await authController.adminPreferences();
      if (!mounted) return;
      setState(() {
        _newRequestNotifications = preferences['new_requests'] != false;
        _accountDeletionNotifications =
            preferences['account_deletions'] != false;
      });
    } catch (e) {
      if (mounted) _showLocalMessage('No se cargaron las preferencias: $e');
    }
  }

  Future<void> _setNewRequestNotifications(bool enabled) async {
    if (_savingPreferences) return;
    setState(() => _savingPreferences = true);
    try {
      final saved = await authController.updateAdminPreferences(
        newRequests: enabled,
        accountDeletions: _accountDeletionNotifications,
      );
      if (!mounted) return;
      setState(() {
        _newRequestNotifications = saved['new_requests'] != false;
        _accountDeletionNotifications = saved['account_deletions'] != false;
      });
    } catch (e) {
      if (mounted) _showLocalMessage('No se guardó la preferencia: $e');
    } finally {
      if (mounted) setState(() => _savingPreferences = false);
    }
  }

  Future<void> _setAdminPushNotifications(bool enabled) async {
    if (_savingPreferences) return;
    setState(() => _savingPreferences = true);
    try {
      if (enabled) {
        await pushNotificationService.enablePushNotifications();
      } else {
        await pushNotificationService.disablePushNotifications();
      }
      if (mounted) {
        setState(() => _pushNotificationsEnabled = enabled);
        _showLocalMessage(enabled
            ? 'Notificaciones push activadas en este teléfono.'
            : 'Notificaciones push desactivadas.');
      }
    } catch (e) {
      if (mounted) {
        _showLocalMessage('No se pudieron cambiar las notificaciones: $e');
      }
    } finally {
      if (mounted) setState(() => _savingPreferences = false);
    }
  }

  Future<void> _loadAdminOptions() async {
    try {
      final results = await Future.wait<List<Map<String, dynamic>>>([
        authController.adminPlans(),
        authController.adminInvites(),
        authController.adminUsers(role: 'admin', status: 'active'),
      ]);
      if (!mounted) return;
      setState(() {
        _plans = results[0];
        _invites = results[1];
        _admins = results[2];
      });
    } catch (e) {
      if (mounted)
        _showLocalMessage('No se pudieron cargar planes e invitaciones: $e');
    }
  }

  Future<void> _showAdministrators() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const ListTile(
              leading: Icon(Icons.admin_panel_settings_outlined),
              title: Text('ADMINISTRADORES DEL GIMNASIO'),
            ),
            if (_admins.isEmpty)
              const ListTile(title: Text('No hay otras cuentas activas.')),
            for (final admin in _admins)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.red.withValues(alpha: .14),
                  child: const Icon(Icons.person_outline, color: AppColors.red),
                ),
                title: Text(
                    '${admin['first_name'] ?? ''} ${admin['last_name'] ?? ''}'
                        .trim()),
                subtitle: Text([
                  if ((admin['email'] ?? '').toString().isNotEmpty)
                    admin['email'].toString(),
                  if ((admin['phone'] ?? '').toString().isNotEmpty)
                    admin['phone'].toString(),
                ].join(' · ')),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadGym() async {
    try {
      final gym = await authController.adminGym();
      final hours =
          Map<String, dynamic>.from(gym['opening_hours'] as Map? ?? {});
      if (!mounted) return;
      setState(() {
        _PrototypeSettings.gymName = (gym['name'] ?? '').toString();
        _PrototypeSettings.gymAddress = (gym['address'] ?? '').toString();
        _PrototypeSettings.gymPhone = (gym['phone'] ?? '').toString();
        _PrototypeSettings.hours = _readGymHours(hours);
      });
    } catch (e) {
      if (mounted)
        _showLocalMessage('No se pudieron cargar los datos del gimnasio: $e');
    }
  }

  Future<void> _editGym() async {
    final values = await _editFields(context, 'DATOS DEL GIMNASIO', [
      'Nombre del gimnasio',
      'Dirección',
      'Teléfono'
    ], [
      _PrototypeSettings.gymName,
      _PrototypeSettings.gymAddress,
      _PrototypeSettings.gymPhone
    ]);
    if (values == null) return;
    try {
      final saved = await authController.updateAdminGym(
          name: values[0],
          address: values[1],
          phone: values[2],
          openingHours: _PrototypeSettings.hours);
      if (!mounted) return;
      setState(() {
        _PrototypeSettings.gymName = saved['name'].toString();
        _PrototypeSettings.gymAddress = saved['address'].toString();
        _PrototypeSettings.gymPhone = saved['phone'].toString();
      });
    } catch (e) {
      _showLocalMessage('No se pudieron guardar los datos: $e');
    }
  }

  Future<void> _editHours() async {
    final hours = Map<String, String>.from(_PrototypeSettings.hours);
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('HORARIOS DE APERTURA'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final day in _weekDays)
                    _GymDayHoursEditor(
                      day: day,
                      value: hours[day] ?? 'Cerrado',
                      onChanged: (value) =>
                          setDialogState(() => hours[day] = value),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(dialogContext, hours),
                child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (result == null) return;
    try {
      final saved = await authController.updateAdminGym(
          name: _PrototypeSettings.gymName,
          address: _PrototypeSettings.gymAddress,
          phone: _PrototypeSettings.gymPhone,
          openingHours: result);
      if (mounted) {
        setState(() => _PrototypeSettings.hours = _readGymHours(
            Map<String, dynamic>.from(
                saved['opening_hours'] as Map? ?? result)));
      }
    } catch (e) {
      _showLocalMessage('No se pudieron guardar los horarios: $e');
    }
  }

  Future<void> _editPlans() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('PLANES DE MEMBRESÍA',
                style: TextStyle(fontWeight: FontWeight.w900)),
            for (final plan in _plans)
              ListTile(
                title: Text(plan['name'].toString()),
                subtitle: Text(
                    '\$${plan['price_mxn']} MXN · ${plan['duration_days']} días · ${plan['min_group_size'] ?? 1}–${plan['max_group_size'] ?? 1} personas · ${plan['active'] == true ? 'Activo' : 'Inactivo'}'),
                trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      await _editPlan(plan);
                      if (mounted) await _loadAdminOptions();
                    }),
              ),
            ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Agregar plan'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await _editPlan(null);
                  if (mounted) await _loadAdminOptions();
                }),
          ]),
        ),
      ),
    );
  }

  Future<void> _editPlan(Map<String, dynamic>? plan) async {
    final controllers = [
      TextEditingController(text: plan?['name']?.toString() ?? ''),
      TextEditingController(text: plan?['price_mxn']?.toString() ?? ''),
      TextEditingController(text: plan?['duration_days']?.toString() ?? '30'),
      TextEditingController(text: plan?['min_group_size']?.toString() ?? '1'),
      TextEditingController(text: plan?['max_group_size']?.toString() ?? '1'),
    ];
    var active = plan?['active'] != false;
    List<String>? values;
    try {
      values = await showDialog<List<String>>(
          context: context,
          builder: (dialogContext) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                  title: Text(plan == null ? 'NUEVO PLAN' : 'EDITAR PLAN'),
                  content: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      for (final (index, label) in [
                        'Nombre',
                        'Precio en MXN',
                        'Duración en días',
                        'Mínimo de personas',
                        'Máximo de personas',
                      ].indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TextField(
                            controller: controllers[index],
                            keyboardType: index == 0
                                ? TextInputType.text
                                : const TextInputType.numberWithOptions(
                                    decimal: true),
                            decoration: InputDecoration(
                              labelText: label,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Plan disponible para clientes'),
                        value: active,
                        onChanged: (value) =>
                            setDialogState(() => active = value),
                      ),
                    ]),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancelar')),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, [
                        ...controllers
                            .map((controller) => controller.text.trim()),
                        active.toString(),
                      ]),
                      child: const Text('Guardar'),
                    ),
                  ],
                ),
              ));
    } finally {
      for (final controller in controllers) {
        controller.dispose();
      }
    }
    if (values == null) return;
    final price = double.tryParse(values[1]);
    final duration = int.tryParse(values[2]);
    final minGroupSize = int.tryParse(values[3]);
    final maxGroupSize = int.tryParse(values[4]);
    if (values[0].trim().isEmpty ||
        price == null ||
        price < 0 ||
        duration == null ||
        duration < 1 ||
        minGroupSize == null ||
        maxGroupSize == null ||
        minGroupSize < 1 ||
        maxGroupSize < minGroupSize) {
      _showLocalMessage(
          'Revisa nombre, precio, duración y cantidad de personas.');
      return;
    }
    try {
      await authController.saveAdminPlan(
          id: plan?['id']?.toString(),
          name: values[0].trim(),
          priceMxn: price,
          durationDays: duration,
          minGroupSize: minGroupSize,
          maxGroupSize: maxGroupSize,
          active: values[5] == 'true');
      await _loadAdminOptions();
    } catch (e) {
      _showLocalMessage('No se pudo guardar el plan: $e');
    }
  }

  Future<void> _manageCodes() async {
    await showModalBottomSheet<void>(
        context: context,
        builder: (sheetContext) => SafeArea(
                child: ListView(
              shrinkWrap: true,
              children: [
                const ListTile(title: Text('INVITACIONES ADMIN')),
                ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Crear token de invitación'),
                    onTap: () async {
                      try {
                        final created =
                            await authController.createAdminInvite();
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        if (!mounted) return;
                        await showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                                  title: const Text('TOKEN DE ADMIN CREADO'),
                                  content: SelectableText(
                                      '${created['token']}\n\nCópialo ahora. El servidor no guarda el token en texto visible.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Entendido'))
                                  ],
                                ));
                        await _loadAdminOptions();
                      } catch (e) {
                        if (mounted)
                          _showLocalMessage('No se pudo crear el token: $e');
                      }
                    }),
                for (final invite in _invites)
                  ListTile(
                    title: Text(invite['revoked_at'] != null
                        ? 'Revocada'
                        : invite['used_at'] != null
                            ? 'Usada'
                            : 'Activa'),
                    subtitle: Text(
                        'Vence: ${invite['expires_at'] ?? 'Sin vencimiento'}'),
                    trailing: invite['revoked_at'] == null &&
                            invite['used_at'] == null
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await authController.revokeAdminInvite(
                                  inviteId: invite['id'].toString());
                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              if (mounted) await _loadAdminOptions();
                            })
                        : null,
                  ),
              ],
            )));
  }

  void _showLocalMessage(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _requestOwnDeactivation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Solicitar baja de administrador'),
        content: const Text(
            'La solicitud deberá ser autorizada por todos los demás administradores activos del gimnasio. Mientras tanto, tu cuenta seguirá funcionando.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enviar solicitud')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await authController.requestAdminDeactivation();
      _showLocalMessage(
          'Solicitud enviada. Los demás administradores deben aprobarla en Solicitudes.');
    } catch (error) {
      _showLocalMessage('No se pudo solicitar la baja: $error');
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Ajustes admin',
      items: _adminNav,
      selected: 4,
      child: Column(children: [
        if (_savingPhoto) const LinearProgressIndicator(),
        MusklCard(
            child: Row(children: [
          ProfilePhotoAvatar(
              image: (_ownProfile['profile_photo_url'] == null ||
                      _ownProfile['profile_photo_url'].toString().isEmpty)
                  ? null
                  : NetworkImage(_ownProfile['profile_photo_url'].toString()),
              name:
                  '${_ownProfile['first_name'] ?? ''} ${_ownProfile['last_name'] ?? ''}',
              allowEdit: false,
              onEdit: () {}),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    '${_ownProfile['first_name'] ?? ''} ${_ownProfile['last_name'] ?? ''}'
                        .trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 17)),
                Text((_ownProfile['email'] ?? '').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                Text(
                    (_ownProfile['phone'] ?? '').toString().isEmpty
                        ? 'Sin teléfono'
                        : _ownProfile['phone'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                _profileBioInline((_ownProfile['bio'] ?? '').toString()),
              ])),
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: _savingPhoto ? null : _openProfileEditMenu,
            icon: const Icon(Icons.edit_outlined),
          ),
        ])),
        _setting('Notificaciones', 'Elige qué avisos recibir',
            Icons.notifications_active_outlined,
            onTap: () =>
                context.push(_notificationsPath(authController.session?.role))),
        _setting('Apariencia y texto', 'Tema y tamaño de letra',
            Icons.text_fields_outlined,
            onTap: () =>
                context.push(_accessibilityPath(authController.session?.role))),
        _setting(
            _PrototypeSettings.gymName,
            'Datos, horarios de apertura y planes de membresía',
            Icons.business_outlined,
            onTap: () => context.push('/admin/gym')),
        _setting(
            'Administradores',
            '${_admins.length} cuenta(s) activa(s) · Ver nombres y contacto',
            Icons.admin_panel_settings_outlined,
            onTap: _showAdministrators),
        _setting(
            'Códigos de invitación',
            '${_invites.where((i) => i['revoked_at'] == null && i['used_at'] == null).length} código(s) activo(s)',
            Icons.key_outlined,
            onTap: _manageCodes),
        _setting(
            'Solicitar baja de administrador',
            'Requiere aprobación de los demás administradores',
            Icons.admin_panel_settings_outlined,
            onTap: _requestOwnDeactivation),
        _setting('Cambiar contraseña', 'Actualiza tus credenciales',
            Icons.lock_outline,
            onTap: () => context.push('/admin/password')),
        const SizedBox(height: 12),
        MusklButton(
            label: 'Cerrar sesión',
            style: MusklButtonStyle.secondary,
            onPressed: authController.signOut),
      ]));
}

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  State<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _audience = 'all';
  String _recipientFilter = 'all';
  String? _groupId;
  DateTime _startsAt = DateTime.now().add(const Duration(minutes: 1));
  DateTime _expiresAt = DateTime.now().add(const Duration(days: 7));
  bool _saving = false;
  late Future<List<Map<String, dynamic>>> _recipients;
  late Future<List<Map<String, dynamic>>> _groups;
  late Future<List<Map<String, dynamic>>> _announcements;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _load() {
    _recipients = authController.announcementRecipients();
    _groups = authController.announcementGroups();
    _announcements = authController.gymAnnouncements();
  }

  void _message(String value) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
  }

  List<Map<String, dynamic>> _filteredRecipients(
          List<Map<String, dynamic>> rows) =>
      rows.where((row) {
        switch (_recipientFilter) {
          case 'clients':
            return row['role'] == 'client';
          case 'trainers':
            return row['role'] == 'trainer';
          case 'overdue':
            return row['role'] == 'client' && row['overdue'] == true;
          default:
            return true;
        }
      }).toList();

  Future<void> _pickDate({required bool start}) async {
    final current = start ? _startsAt : _expiresAt;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    final chosen =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (start) {
        _startsAt = chosen;
        if (!_expiresAt.isAfter(chosen)) {
          _expiresAt = chosen.add(const Duration(days: 1));
        }
      } else if (chosen.isAfter(_startsAt)) {
        _expiresAt = chosen;
      }
    });
  }

  Future<void> _saveGroup() async {
    if (_selectedIds.isEmpty) {
      _message('Selecciona primero a las personas que formarán el grupo.');
      return;
    }
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('GUARDAR GRUPO'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'Nombre del grupo',
            hintText: 'Ej. Avisos de mantenimiento',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Guardar grupo'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    try {
      final group = await authController.createAnnouncementGroup(
        name: name,
        memberIds: _selectedIds.toList(),
      );
      if (!mounted) return;
      setState(() {
        _groupId = group['id'].toString();
        _audience = 'group';
        _groups = authController.announcementGroups();
      });
      _message('Grupo guardado con ${_selectedIds.length} personas.');
    } catch (e) {
      _message('No se pudo guardar el grupo: $e');
    }
  }

  Future<void> _deleteGroup(Map<String, dynamic> group) async {
    try {
      await authController.deleteAnnouncementGroup(
          groupId: group['id'].toString());
      if (!mounted) return;
      setState(() {
        if (_groupId == group['id'].toString()) _groupId = null;
        _groups = authController.announcementGroups();
      });
    } catch (e) {
      _message('No se pudo borrar el grupo: $e');
    }
  }

  Future<void> _create() async {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      _message('Escribe un título y el texto del aviso.');
      return;
    }
    if (_audience == 'selected' && _selectedIds.isEmpty) {
      _message('Selecciona a quién enviar el aviso.');
      return;
    }
    if (_audience == 'group' && _groupId == null) {
      _message('Elige un grupo guardado.');
      return;
    }
    if (!_expiresAt.isAfter(_startsAt)) {
      _message('El aviso debe vencer después de publicarse.');
      return;
    }
    setState(() => _saving = true);
    try {
      final result = await authController.createGymAnnouncement(
        title: _title.text.trim(),
        body: _body.text.trim(),
        audience: _audience,
        startsAt: _startsAt,
        expiresAt: _expiresAt,
        recipientIds:
            _audience == 'selected' ? _selectedIds.toList() : const [],
        groupId: _audience == 'group' ? _groupId : null,
      );
      if (!mounted) return;
      setState(() {
        _title.clear();
        _body.clear();
        _announcements = authController.gymAnnouncements();
      });
      _message(result['published'] == true
          ? 'Aviso publicado para ${result['recipient_count']} personas. Se preparó para enviar a sus teléfonos.'
          : 'Aviso programado para ${_startsAt.toLocal()}.');
    } catch (e) {
      _message('No se pudo guardar el aviso: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteAnnouncement(Map<String, dynamic> item) async {
    try {
      await authController.deleteGymAnnouncement(
          announcementId: item['id'].toString());
      if (mounted)
        setState(() => _announcements = authController.gymAnnouncements());
    } catch (e) {
      _message('No se pudo quitar el aviso: $e');
    }
  }

  String _audienceLabel(String value) => switch (value) {
        'all' => 'Todos: socios y entrenadores',
        'clients' => 'Socios en general',
        'trainers' => 'Entrenadores',
        'overdue_clients' => 'Socios con membresía vencida',
        'selected' => 'Personas seleccionadas',
        'group' => 'Grupo guardado',
        _ => value,
      };

  @override
  Widget build(BuildContext context) => WorkspacePage(
        title: 'Avisos del gimnasio',
        kicker: 'ADMINISTRACIÓN',
        items: _adminNav,
        selected: 3,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MusklCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('CREAR AVISO',
                      style: TextStyle(
                          fontWeight: FontWeight.w900, letterSpacing: .6)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    maxLength: 100,
                    decoration: const InputDecoration(
                        labelText: 'Título', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _body,
                    maxLength: 1200,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                        labelText: 'Anuncio',
                        hintText: 'Escribe el aviso para tus socios...',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _audience,
                    decoration: const InputDecoration(
                        labelText: 'Destinatarios',
                        border: OutlineInputBorder()),
                    items: [
                      for (final value in [
                        'all',
                        'clients',
                        'overdue_clients',
                        'trainers',
                        'selected',
                        'group'
                      ])
                        DropdownMenuItem(
                            value: value, child: Text(_audienceLabel(value))),
                    ],
                    onChanged: (value) =>
                        setState(() => _audience = value ?? 'all'),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton.icon(
                      onPressed: () => _pickDate(start: true),
                      icon: const Icon(Icons.schedule),
                      label: Text(
                          'Publicar · ${_startsAt.day}/${_startsAt.month} ${TimeOfDay.fromDateTime(_startsAt).format(context)}'),
                    )),
                    const SizedBox(width: 8),
                    Expanded(
                        child: OutlinedButton.icon(
                      onPressed: () => _pickDate(start: false),
                      icon: const Icon(Icons.timer_off_outlined),
                      label: Text(
                          'Vence · ${_expiresAt.day}/${_expiresAt.month} ${TimeOfDay.fromDateTime(_expiresAt).format(context)}'),
                    )),
                  ]),
                  if (_audience == 'selected') ...[
                    _section('Elegir destinatarios',
                        action: 'Guardar grupo', onAction: _saveGroup),
                    Wrap(spacing: 6, children: [
                      for (final option in const [
                        ('all', 'Todos'),
                        ('clients', 'Socios'),
                        ('trainers', 'Entrenadores'),
                        ('overdue', 'Vencidos')
                      ])
                        ChoiceChip(
                            label: Text(option.$2),
                            selected: _recipientFilter == option.$1,
                            onSelected: (_) =>
                                setState(() => _recipientFilter = option.$1)),
                    ]),
                    Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            final rows = await _recipients;
                            if (!mounted) return;
                            setState(() {
                              final visible = _filteredRecipients(rows)
                                  .map((r) => r['id'].toString());
                              if (visible.every(_selectedIds.contains)) {
                                _selectedIds.removeAll(visible);
                              } else {
                                _selectedIds.addAll(visible);
                              }
                            });
                          },
                          icon: const Icon(Icons.select_all),
                          label: Text(
                              'Seleccionar todos · ${_selectedIds.length} seleccionados'),
                        )),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _recipients,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting)
                          return const Center(
                              child: CircularProgressIndicator());
                        if (snapshot.hasError)
                          return Text(
                              'No se pudieron cargar los destinatarios: ${snapshot.error}');
                        final rows = _filteredRecipients(snapshot.data ?? []);
                        if (rows.isEmpty)
                          return const Text(
                              'No hay personas en esta categoría.');
                        return ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 280),
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              for (final row in rows)
                                CheckboxListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  value: _selectedIds
                                      .contains(row['id'].toString()),
                                  title: Text(
                                      '${row['first_name']} ${row['last_name']}'),
                                  subtitle: Text(row['role'] == 'trainer'
                                      ? 'Entrenador · ${row['email']}'
                                      : 'Socio ${row['member_number'] ?? ''} · ${row['membership_plan'] ?? 'Sin plan'}${row['overdue'] == true ? ' · VENCIDA' : ''}'),
                                  onChanged: (selected) => setState(() {
                                    final id = row['id'].toString();
                                    if (selected == true) {
                                      _selectedIds.add(id);
                                    } else {
                                      _selectedIds.remove(id);
                                    }
                                  }),
                                )
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  if (_audience == 'group') ...[
                    const SizedBox(height: 10),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _groups,
                      builder: (context, snapshot) {
                        final groups = snapshot.data ?? [];
                        if (groups.isEmpty)
                          return const Text(
                              'No hay grupos guardados. Usa “Personas seleccionadas” para crear uno.');
                        return DropdownButtonFormField<String>(
                          value:
                              groups.any((g) => g['id'].toString() == _groupId)
                                  ? _groupId
                                  : null,
                          decoration: const InputDecoration(
                              labelText: 'Grupo guardado',
                              border: OutlineInputBorder()),
                          items: [
                            for (final group in groups)
                              DropdownMenuItem(
                                  value: group['id'].toString(),
                                  child: Text(
                                      '${group['name']} · ${group['member_count']} personas'))
                          ],
                          onChanged: (value) =>
                              setState(() => _groupId = value),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 14),
                  MusklButton(
                      label: _saving ? 'Guardando...' : 'Guardar aviso',
                      icon: Icons.campaign_outlined,
                      loading: _saving,
                      onPressed: _saving ? null : _create),
                ]),
          ),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _groups,
            builder: (context, snapshot) {
              final groups = snapshot.data ?? [];
              if (groups.isEmpty) return const SizedBox.shrink();
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section('Grupos guardados'),
                    for (final group in groups)
                      MusklCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.group_outlined,
                              color: AppColors.accent),
                          title: Text(group['name'].toString()),
                          subtitle:
                              Text('${group['member_count']} destinatarios'),
                          trailing: IconButton(
                            tooltip: 'Eliminar grupo',
                            onPressed: () => _deleteGroup(group),
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.red),
                          ),
                        ),
                      ),
                  ]);
            },
          ),
          _section('Avisos publicados y programados'),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _announcements,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              if (snapshot.hasError)
                return Text(
                    'No se pudieron cargar los avisos: ${snapshot.error}');
              final rows = snapshot.data ?? [];
              if (rows.isEmpty)
                return const Text('No hay avisos activos ni programados.');
              return Column(children: [
                for (final row in rows)
                  MusklCard(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Icon(Icons.campaign_outlined,
                            color: AppColors.red),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(row['title'].toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Text(row['body'].toString()),
                              const SizedBox(height: 6),
                              Text(
                                  '${row['published'] == true ? 'Publicado' : 'Programado'} · ${row['recipient_count']} destinatarios · vence ${DateTime.tryParse(row['expires_at'].toString())?.toLocal().toString().substring(0, 16) ?? ''}',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11)),
                            ])),
                        IconButton(
                            tooltip: 'Eliminar aviso',
                            onPressed: () => _deleteAnnouncement(row),
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.red)),
                      ]))
              ]);
            },
          ),
        ]),
      );
}

class AdminGymSettingsScreen extends StatefulWidget {
  const AdminGymSettingsScreen({super.key});

  @override
  State<AdminGymSettingsScreen> createState() => _AdminGymSettingsScreenState();
}

class _AdminGymSettingsScreenState extends State<AdminGymSettingsScreen> {
  Map<String, dynamic> _gym = {};
  List<Map<String, dynamic>> _plans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait<dynamic>([
        authController.adminGym(),
        authController.adminPlans(),
      ]);
      if (mounted)
        setState(() {
          _gym = results[0] as Map<String, dynamic>;
          _plans = results[1] as List<Map<String, dynamic>>;
          _loading = false;
        });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      _message('No se pudieron cargar los datos del gimnasio: $e');
    }
  }

  void _message(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editPlan(Map<String, dynamic>? plan) async {
    final values = await _editFields(
        context, plan == null ? 'NUEVA MEMBRESÍA' : 'EDITAR MEMBRESÍA', [
      'Nombre del plan',
      'Precio MXN',
      'Duración en días',
      'Mínimo de personas',
      'Máximo de personas'
    ], [
      plan?['name']?.toString() ?? '',
      plan?['price_mxn']?.toString() ?? '',
      plan?['duration_days']?.toString() ?? '30',
      plan?['min_group_size']?.toString() ?? '1',
      plan?['max_group_size']?.toString() ?? '1',
    ]);
    if (values == null) return;
    final price = double.tryParse(values[1]);
    final days = int.tryParse(values[2]);
    final min = int.tryParse(values[3]);
    final max = int.tryParse(values[4]);
    if (values[0].trim().isEmpty ||
        price == null ||
        days == null ||
        min == null ||
        max == null ||
        price < 0 ||
        days < 1 ||
        min < 1 ||
        max < min) {
      _message('Revisa nombre, precio, duración y cantidad de personas.');
      return;
    }
    try {
      await authController.saveAdminPlan(
        id: plan?['id']?.toString(),
        name: values[0].trim(),
        priceMxn: price,
        durationDays: days,
        minGroupSize: min,
        maxGroupSize: max,
        active: plan?['active'] != false,
      );
      await _load();
      _message('Plan de membresía guardado.');
    } catch (e) {
      _message('No se pudo guardar el plan: $e');
    }
  }

  Future<void> _editInfo() async {
    final values = await _editFields(context, 'DATOS DEL GIMNASIO', [
      'Nombre',
      'Dirección',
      'Teléfono'
    ], [
      (_gym['name'] ?? '').toString(),
      (_gym['address'] ?? '').toString(),
      (_gym['phone'] ?? '').toString()
    ]);
    if (values == null) return;
    try {
      final saved = await authController.updateAdminGym(
          name: values[0],
          address: values[1],
          phone: values[2],
          openingHours: Map<String, String>.from(_readGymHours(
              Map<String, dynamic>.from(_gym['opening_hours'] as Map? ?? {}))));
      if (mounted) setState(() => _gym = saved);
      _message('Datos del gimnasio guardados.');
    } catch (e) {
      _message('No se pudieron guardar los datos: $e');
    }
  }

  Future<void> _editHours() async {
    final hours = _readGymHours(
        Map<String, dynamic>.from(_gym['opening_hours'] as Map? ?? {}));
    final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
                  title: const Text('HORARIOS DE APERTURA'),
                  content: SizedBox(
                      width: 480,
                      child: SingleChildScrollView(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        for (final day in _weekDays)
                          _GymDayHoursEditor(
                              day: day,
                              value: hours[day] ?? 'Cerrado',
                              onChanged: (value) =>
                                  setDialogState(() => hours[day] = value))
                      ]))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, hours),
                        child: const Text('Guardar'))
                  ],
                )));
    if (result == null) return;
    try {
      final saved = await authController.updateAdminGym(
          name: (_gym['name'] ?? '').toString(),
          address: (_gym['address'] ?? '').toString(),
          phone: (_gym['phone'] ?? '').toString(),
          openingHours: result);
      if (mounted) setState(() => _gym = saved);
      _message('Horarios actualizados.');
    } catch (e) {
      _message('No se pudieron guardar los horarios: $e');
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
        title: 'Gimnasio',
        kicker: 'ADMINISTRACIÓN',
        items: _adminNav,
        selected: 4,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                MusklCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('INFORMACIÓN DEL GIMNASIO',
                          style: TextStyle(
                              color: AppColors.textAccent,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text((_gym['name'] ?? 'Gimnasio').toString(),
                          style: Theme.of(context).textTheme.titleLarge),
                      if ((_gym['address'] ?? '').toString().isNotEmpty)
                        Text((_gym['address'] ?? '').toString()),
                      if ((_gym['phone'] ?? '').toString().isNotEmpty)
                        Text('Tel. ${_gym['phone']}'),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                          onPressed: _editInfo,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar información')),
                    ])),
                _section('Horarios de apertura'),
                MusklCard(
                    child: Column(children: [
                  for (final day in _weekDays)
                    ListTile(
                        dense: true,
                        title: Text(day),
                        trailing: Text(_readGymHours(Map<String, dynamic>.from(
                                _gym['opening_hours'] as Map? ?? {}))[day] ??
                            'Cerrado'))
                ])),
                Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                        onPressed: _editHours,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar horarios'))),
                _section('Planes de membresía',
                    action: 'Agregar plan', onAction: () => _editPlan(null)),
                if (_plans.isEmpty)
                  const MusklCard(
                      child: Text('Todavía no hay planes configurados.')),
                for (final plan in _plans)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: MusklCard(
                      child: Row(children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.card_membership,
                              color: AppColors.red),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(plan['name'].toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                              const SizedBox(height: 3),
                              Text(
                                '\$${plan['price_mxn']} MXN · ${plan['duration_days']} días',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 12),
                              ),
                              Text(
                                '${plan['min_group_size'] ?? 1}–${plan['max_group_size'] ?? 1} personas · ${plan['active'] == true ? 'Disponible' : 'Pausado'}',
                                style: TextStyle(
                                    color: plan['active'] == true
                                        ? AppColors.accent
                                        : AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Editar plan',
                          onPressed: () => _editPlan(plan),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 8),
              ]),
      );
}

class AdminMembershipPlansScreen extends StatefulWidget {
  const AdminMembershipPlansScreen({super.key});

  @override
  State<AdminMembershipPlansScreen> createState() =>
      _AdminMembershipPlansScreenState();
}

class _AdminMembershipPlansScreenState
    extends State<AdminMembershipPlansScreen> {
  late Future<List<Map<String, dynamic>>> _plans;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _plans = authController.adminPlans();

  Future<void> _edit(Map<String, dynamic>? plan) async {
    final values = await _editFields(
        context, plan == null ? 'NUEVA MEMBRESÍA' : 'EDITAR MEMBRESÍA', [
      'Nombre del plan',
      'Precio MXN',
      'Duración en días',
      'Mínimo de personas',
      'Máximo de personas'
    ], [
      plan?['name']?.toString() ?? '',
      plan?['price_mxn']?.toString() ?? '',
      plan?['duration_days']?.toString() ?? '30',
      plan?['min_group_size']?.toString() ?? '1',
      plan?['max_group_size']?.toString() ?? '1'
    ]);
    if (values == null) return;
    final price = double.tryParse(values[1]);
    final days = int.tryParse(values[2]);
    final min = int.tryParse(values[3]);
    final max = int.tryParse(values[4]);
    if (values[0].isEmpty ||
        price == null ||
        days == null ||
        min == null ||
        max == null ||
        price < 0 ||
        days < 1 ||
        min < 1 ||
        max < min) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Revisa nombre, precio, duración y cantidad de personas.')));
      return;
    }
    try {
      await authController.saveAdminPlan(
          id: plan?['id']?.toString(),
          name: values[0],
          priceMxn: price,
          durationDays: days,
          minGroupSize: min,
          maxGroupSize: max,
          active: plan?['active'] != false);
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo guardar el plan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Membresías',
      kicker: 'ADMINISTRACIÓN',
      items: _adminNav,
      selected: 4,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _plans,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text(
                'No se pudieron cargar las membresías: ${snapshot.error}');
          final plans = snapshot.data ?? [];
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.push('/admin/benefits'),
                  icon: const Icon(Icons.card_giftcard_outlined),
                  label: const Text('Promociones y pases de cortesía'),
                ),
                const SizedBox(height: 10),
                for (final plan in plans)
                  MusklCard(
                      child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.card_membership,
                              color: AppColors.red),
                          title: Text(plan['name'].toString()),
                          subtitle: Text(
                              '\$${plan['price_mxn'] ?? 0} MXN · ${plan['duration_days']} días · ${plan['min_group_size'] ?? 1}–${plan['max_group_size'] ?? 1} personas · ${plan['active'] == true ? 'Disponible' : 'Inactiva'}'),
                          trailing: IconButton(
                              onPressed: () => _edit(plan),
                              icon: const Icon(Icons.edit_outlined)))),
                const SizedBox(height: 12),
                MusklButton(
                    label: 'Agregar membresía',
                    icon: Icons.add,
                    onPressed: () => _edit(null)),
              ]);
        },
      ));
}

class AdminBenefitPassesScreen extends StatefulWidget {
  const AdminBenefitPassesScreen({super.key});

  @override
  State<AdminBenefitPassesScreen> createState() =>
      _AdminBenefitPassesScreenState();
}

class _AdminBenefitPassesScreenState extends State<AdminBenefitPassesScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _durationController = TextEditingController(text: '7');
  late Future<List<Map<String, dynamic>>> _clients;
  late Future<List<Map<String, dynamic>>> _passes;
  late Future<List<Map<String, dynamic>>> _templates;
  String? _clientId;
  String? _templateId;
  String _type = 'membership_extension';
  int _durationDays = 7;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _clients = authController.adminUsers(role: 'client');
    _passes = authController.adminCourtesyPasses();
    _templates = authController.adminBenefitTemplates();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _assign() async {
    final clientId = _clientId;
    if (clientId == null) {
      _message('Elige al socio que recibirá el beneficio.');
      return;
    }
    if (_title.text.trim().isEmpty) {
      _message('Escribe el nombre de la promoción o del pase.');
      return;
    }
    final durationDays = int.tryParse(_durationController.text.trim());
    if (durationDays == null || durationDays < 1 || durationDays > 365) {
      _message('La vigencia debe ser de 1 a 365 días.');
      return;
    }
    _durationDays = durationDays;
    var saveForReuse = false;
    if (_templateId == null) {
      saveForReuse = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Guardar promoción'),
              content: const Text(
                  '¿Quieres guardar esta promoción para volver a usarla con otro socio?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Solo usar esta vez')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Guardar para después')),
              ],
            ),
          ) ??
          false;
      if (!mounted) return;
    }
    setState(() => _saving = true);
    try {
      await authController.createAdminCourtesyPass(
        clientId: clientId,
        templateId: _templateId,
        title: _templateId == null ? _title.text.trim() : null,
        description: _templateId == null ? _description.text.trim() : null,
        benefitType: _templateId == null ? _type : null,
        durationDays: _templateId == null ? durationDays : null,
        saveForReuse: saveForReuse,
      );
      if (!mounted) return;
      _title.clear();
      _description.clear();
      _durationController.text = '7';
      setState(() {
        _templateId = null;
        _passes = authController.adminCourtesyPasses();
        _templates = authController.adminBenefitTemplates();
      });
      _message(_type == 'membership_extension'
          ? 'Pase asignado y vencimiento actualizado.'
          : 'Pase asignado durante $_durationDays días.');
    } catch (error) {
      if (mounted) _message('No se pudo asignar el pase: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  String _dateLabel(Object? value) {
    final text = value?.toString() ?? '';
    final parts = text.split('-');
    if (parts.length != 3) return text.isEmpty ? 'Sin fecha' : text;
    return '${parts[2].substring(0, 2)}/${parts[1]}/${parts[0]}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Promociones y pases')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Text('BENEFICIOS PARA SOCIOS',
                  style: TextStyle(
                      color: AppColors.textAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1)),
              const SizedBox(height: 6),
              Text(
                  'Asigna días extra de membresía o un pase para un evento. Los beneficios quedan registrados y se notifican al socio.',
                  style: TextStyle(color: AppColors.textMuted, height: 1.4)),
              const SizedBox(height: 16),
              MusklCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('CREAR Y ASIGNAR',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _templates,
                      builder: (context, snapshot) {
                        final templates = snapshot.data ?? [];
                        return DropdownButtonFormField<String>(
                          value: _templateId ?? '',
                          decoration: const InputDecoration(
                              labelText: 'Promoción guardada',
                              border: OutlineInputBorder()),
                          items: [
                            const DropdownMenuItem(
                                value: '',
                                child: Text('Crear una nueva promoción')),
                            for (final template in templates)
                              DropdownMenuItem(
                                value: template['id'].toString(),
                                child: Text(
                                  '${template['title']} · ${template['duration_days']} días',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  final id = value == null || value.isEmpty
                                      ? null
                                      : value;
                                  Map<String, dynamic>? template;
                                  for (final row in templates) {
                                    if (row['id'].toString() == id) {
                                      template = row;
                                      break;
                                    }
                                  }
                                  setState(() {
                                    _templateId = id;
                                    if (template != null) {
                                      _title.text =
                                          template['title'].toString();
                                      _description.text =
                                          template['description'].toString();
                                      _type =
                                          template['benefit_type'].toString();
                                      _durationDays =
                                          (template['duration_days'] as num)
                                              .toInt();
                                      _durationController.text =
                                          '$_durationDays';
                                    } else {
                                      _title.clear();
                                      _description.clear();
                                    }
                                  });
                                },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _clients,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const LinearProgressIndicator();
                        }
                        if (snapshot.hasError) {
                          return Text(
                              'No se pudieron cargar los socios: ${snapshot.error}');
                        }
                        final clients = (snapshot.data ?? [])
                            .where((client) =>
                                client['status'] == 'active' ||
                                client['status'] == 'active_no_onboarding')
                            .toList();
                        if (clients.isEmpty) {
                          return const Text(
                              'No hay socios activos para asignarles un beneficio.');
                        }
                        final selectedExists = clients.any(
                            (client) => client['id'].toString() == _clientId);
                        return DropdownButtonFormField<String>(
                          value: selectedExists ? _clientId : null,
                          decoration: const InputDecoration(
                              labelText: 'Socio', border: OutlineInputBorder()),
                          items: [
                            for (final client in clients)
                              DropdownMenuItem(
                                value: client['id'].toString(),
                                child: Text(
                                    '${client['first_name']} ${client['last_name']} · ${client['member_number'] ?? ''}',
                                    overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _clientId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _title,
                      maxLength: 100,
                      onChanged: (_) {
                        if (_templateId != null) {
                          setState(() => _templateId = null);
                        }
                      },
                      decoration: const InputDecoration(
                          labelText: 'Nombre del beneficio',
                          hintText: 'Ej. Semana de cortesía',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _description,
                      maxLength: 500,
                      minLines: 2,
                      maxLines: 4,
                      onChanged: (_) {
                        if (_templateId != null) {
                          setState(() => _templateId = null);
                        }
                      },
                      decoration: const InputDecoration(
                          labelText: 'Motivo o detalles (opcional)',
                          hintText: 'Ej. promoción de aniversario o cortesía',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: _type,
                      decoration: const InputDecoration(
                          labelText: 'Tipo de beneficio',
                          border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(
                            value: 'membership_extension',
                            child: Text('Días extra de membresía')),
                        DropdownMenuItem(
                            value: 'event_pass',
                            child: Text('Pase para evento')),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                                _templateId = null;
                                _type = value ?? 'membership_extension';
                              }),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _durationController,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _type == 'membership_extension'
                            ? 'Días extra de membresía'
                            : 'Vigencia del pase en días',
                        border: const OutlineInputBorder(),
                        helperText: _type == 'membership_extension'
                            ? 'Se agregan al vencimiento actual o desde hoy si ya venció.'
                            : 'El pase será válido desde hoy por esta cantidad de días.',
                      ),
                      onChanged: (value) {
                        final days = int.tryParse(value);
                        setState(() {
                          _templateId = null;
                          if (days != null && days >= 1 && days <= 365) {
                            _durationDays = days;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    MusklButton(
                      label: _saving ? 'Asignando…' : 'Asignar beneficio',
                      icon: Icons.card_giftcard_outlined,
                      loading: _saving,
                      onPressed: _saving ? null : _assign,
                    ),
                  ],
                ),
              ),
              _section('Beneficios asignados'),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _passes,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text(
                        'No se pudieron cargar los beneficios: ${snapshot.error}');
                  }
                  final passes = snapshot.data ?? [];
                  if (passes.isEmpty) {
                    return const MusklCard(
                        child: Text('Todavía no se han asignado beneficios.'));
                  }
                  return Column(children: [
                    for (final pass in passes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: MusklCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    AppColors.red.withValues(alpha: .13),
                                child: Icon(
                                    pass['benefit_type'] ==
                                            'membership_extension'
                                        ? Icons.calendar_month_outlined
                                        : Icons.confirmation_number_outlined,
                                    color: AppColors.red),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        pass['title']?.toString() ??
                                            'Beneficio',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${pass['first_name'] ?? ''} ${pass['last_name'] ?? ''} · Socio ${pass['member_number'] ?? '—'}',
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      pass['benefit_type'] ==
                                              'membership_extension'
                                          ? '+${pass['extra_days']} días · vence ${_dateLabel(pass['membership_ends_on_after'])}'
                                          : pass['valid_for_days'] != null
                                              ? 'Pase · ${pass['valid_for_days']} días${pass['valid_until'] == null ? '' : ' · vence ${_dateLabel(pass['valid_until'])}'}'
                                              : 'Pase de evento${pass['event_date'] == null ? '' : ' · ${_dateLabel(pass['event_date'])}'}',
                                      style: TextStyle(
                                          color: AppColors.accent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    if ((pass['description'] ?? '')
                                        .toString()
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 5),
                                      Text(pass['description'].toString()),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ]);
                },
              ),
            ],
          ),
        ),
      );
}

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key, this.initialSection = 0});
  final int initialSection;
  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  late Future<List<Map<String, dynamic>>> _requests;
  late Future<List<Map<String, dynamic>>> _deletionRequests;
  late Future<List<Map<String, dynamic>>> _adminDeactivationRequests;
  late Future<List<Map<String, dynamic>>> _trainerDeactivationRequests;
  late int _requestSection = widget.initialSection;

  bool get _showDeletions => _requestSection == 1;
  bool get _showAdminDeactivations => _requestSection == 2;
  bool get _showTrainerDeactivations => _requestSection == 3;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _requests = authController.staffRequests();
    _deletionRequests = authController.accountDeletionRequests();
    _adminDeactivationRequests = authController.adminDeactivationRequests();
    _trainerDeactivationRequests = authController.trainerDeactivationRequests();
  }

  Future<void> _review(Map<String, dynamic> request, bool approved) async {
    try {
      await authController.reviewStaffRequest(
          userId: request['id'].toString(),
          approved: approved,
          reason: approved ? null : 'Solicitud rechazada por el gimnasio.');
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(approved ? 'Solicitud aprobada.' : 'Solicitud rechazada.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo revisar: $e')));
      }
    }
  }

  Future<void> _showCertificateLink(
      Map<String, dynamic> request, Map<String, dynamic> certificate) async {
    try {
      final url = await authController.trainerCertificationDownloadUrl(
        trainerId: request['id'].toString(),
        certificationId: certificate['id'].toString(),
      );
      if (!mounted) return;
      await _showCertificationPreview(
        context,
        title: certificate['title']?.toString() ?? 'Certificado',
        url: url,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo obtener el certificado: $e')));
      }
    }
  }

  Future<void> _reviewDeletion(
      Map<String, dynamic> request, bool approved) async {
    try {
      await authController.reviewAccountDeletionRequest(
          requestId: request['id'].toString(),
          approved: approved,
          note: approved
              ? 'Aprobada por el administrador.'
              : 'Rechazada por el administrador.');
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(approved
              ? 'Baja aprobada. La cuenta se podrá reactivar durante 30 días; después se eliminarán sus datos.'
              : 'Solicitud de baja rechazada.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo revisar la baja: $e')));
      }
    }
  }

  Future<void> _reviewAdminDeactivation(
      Map<String, dynamic> request, bool approved) async {
    try {
      final result = await authController.reviewAdminDeactivationRequest(
          requestId: request['id'].toString(), approved: approved);
      if (!mounted) return;
      setState(_reload);
      final completed = result['deactivated'] == true;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(!approved
            ? 'Solicitud de baja de administrador rechazada.'
            : completed
                ? 'Solicitud autorizada. La cuenta quedó desactivada.'
                : 'Autorización registrada. Faltan votos de otros administradores.'),
      ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo revisar la solicitud: $error')));
      }
    }
  }

  Future<void> _reviewTrainerDeactivation(
      Map<String, dynamic> request, bool approved) async {
    try {
      await authController.reviewTrainerDeactivationRequest(
          requestId: request['id'].toString(), approved: approved);
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(approved
              ? 'Solicitud aprobada. La cuenta del entrenador quedó desactivada.'
              : 'Solicitud de baja rechazada.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo revisar la solicitud: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
      title: 'Solicitudes',
      items: _adminNav,
      selected: 0,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, children: [
          ChoiceChip(
              label: const Text('PERSONAL'),
              selected: _requestSection == 0,
              onSelected: (_) => setState(() => _requestSection = 0)),
          ChoiceChip(
              label: const Text('BAJAS DE CLIENTES'),
              selected: _requestSection == 1,
              onSelected: (_) => setState(() => _requestSection = 1)),
          ChoiceChip(
              label: const Text('BAJA ADMIN'),
              selected: _requestSection == 2,
              onSelected: (_) => setState(() => _requestSection = 2)),
          ChoiceChip(
              label: const Text('BAJA ENTRENADOR'),
              selected: _requestSection == 3,
              onSelected: (_) => setState(() => _requestSection = 3)),
        ]),
        const SizedBox(height: 16),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _showAdminDeactivations
              ? _adminDeactivationRequests
              : _showTrainerDeactivations
                  ? _trainerDeactivationRequests
                  : _showDeletions
                      ? _deletionRequests
                      : _requests,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text(
                  'No se pudieron cargar las solicitudes: ${snapshot.error}',
                  style: TextStyle(color: AppColors.textAccent));
            }
            final requests = snapshot.data ?? [];
            if (requests.isEmpty)
              return Text(_showAdminDeactivations
                  ? 'No hay solicitudes de baja de administrador pendientes.'
                  : _showTrainerDeactivations
                      ? 'No hay solicitudes de baja de entrenador pendientes.'
                      : _showDeletions
                          ? 'No hay solicitudes de baja pendientes.'
                          : 'No hay solicitudes pendientes.');
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final request in requests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MusklCard(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                (_showAdminDeactivations
                                        ? request['admin_name']
                                        : _showTrainerDeactivations
                                            ? request['trainer_name']
                                            : '${request['first_name']} ${request['last_name']}')
                                    .toString()
                                    .toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 19, fontWeight: FontWeight.bold)),
                            Text(_showAdminDeactivations
                                ? 'ADMINISTRADOR · ${request['email']}'
                                : _showTrainerDeactivations
                                    ? 'ENTRENADOR · ${request['email']}'
                                    : _showDeletions
                                        ? 'CLIENTE · ${request['email']} · Socio ${request['member_number'] ?? '—'}'
                                        : '${request['role'] == 'client' ? 'Socio' : request['role'] == 'trainer' ? 'Entrenador' : 'Administrador'} · ${request['email']}${request['role'] == 'client' && request['member_number'] != null ? ' · Nº ${request['member_number']}' : ''}'),
                            if (_showAdminDeactivations) ...[
                              const SizedBox(height: 8),
                              Text(
                                  'Aprobaciones: ${request['approvals_count'] ?? 0} de ${request['required_approvals'] ?? 0} administradores activos'),
                              if (request['is_requester'] == true)
                                const Text(
                                    'Tu solicitud espera la decisión de los demás administradores.'),
                              if (request['is_requester'] != true &&
                                  request['approved_by_current_admin'] == true)
                                const Text(
                                    'Ya registraste tu aprobación; falta que los demás respondan.'),
                            ],
                            if (_showTrainerDeactivations) ...[
                              Text(
                                  'Socios asignados: ${request['active_clients'] ?? 0}'),
                              Text('Solicitada: ${request['requested_at']}',
                                  style: TextStyle(color: AppColors.textMuted)),
                              if ((request['active_clients'] as num? ?? 0) > 0)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                      'Reasigna sus socios antes de aprobar la baja.'),
                                ),
                            ],
                            if (_showDeletions &&
                                request['requested_at'] != null)
                              Text('Solicitada: ${request['requested_at']}',
                                  style: TextStyle(color: AppColors.textMuted)),
                            if (_showDeletions &&
                                request['note'] != null &&
                                request['note'].toString().isNotEmpty)
                              Text('Motivo: ${request['note']}'),
                            if (!_showDeletions &&
                                !_showAdminDeactivations &&
                                !_showTrainerDeactivations &&
                                request['specialty'] != null)
                              Text('Especialidad: ${request['specialty']}',
                                  style: TextStyle(color: AppColors.textMuted)),
                            if (!_showDeletions &&
                                !_showAdminDeactivations &&
                                !_showTrainerDeactivations &&
                                request['role'] == 'trainer')
                              for (final rawCertificate
                                  in (request['certifications'] as List? ?? []))
                                Builder(builder: (context) {
                                  final certificate = Map<String, dynamic>.from(
                                      rawCertificate as Map);
                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () => _showCertificateLink(
                                          request, certificate),
                                      icon: const Icon(Icons.lock_clock),
                                      label: Text(
                                          'Ver certificado · ${certificate['title']}'),
                                    ),
                                  );
                                }),
                            const SizedBox(height: 12),
                            if (_showAdminDeactivations &&
                                request['is_requester'] != true &&
                                request['approved_by_current_admin'] != true)
                              Row(children: [
                                Expanded(
                                    child: MusklButton(
                                        label: 'Rechazar',
                                        style: MusklButtonStyle.secondary,
                                        onPressed: () =>
                                            _reviewAdminDeactivation(
                                                request, false))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: MusklButton(
                                        label: 'Autorizar baja',
                                        style: MusklButtonStyle.primary,
                                        onPressed: () =>
                                            _reviewAdminDeactivation(
                                                request, true))),
                              ])
                            else if (_showTrainerDeactivations)
                              Row(children: [
                                Expanded(
                                    child: MusklButton(
                                        label: 'Rechazar',
                                        style: MusklButtonStyle.secondary,
                                        onPressed: () =>
                                            _reviewTrainerDeactivation(
                                                request, false))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: MusklButton(
                                        label: 'Aprobar baja',
                                        style: MusklButtonStyle.primary,
                                        onPressed: (request['active_clients']
                                                        as num? ??
                                                    0) >
                                                0
                                            ? null
                                            : () => _reviewTrainerDeactivation(
                                                request, true))),
                              ])
                            else if (!_showAdminDeactivations)
                              Row(children: [
                                Expanded(
                                    child: MusklButton(
                                        label: 'Rechazar',
                                        style: MusklButtonStyle.secondary,
                                        onPressed: () => _showDeletions
                                            ? _reviewDeletion(request, false)
                                            : _review(request, false))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: MusklButton(
                                        label: 'Aprobar',
                                        style: MusklButtonStyle.primary,
                                        onPressed: () => _showDeletions
                                            ? _reviewDeletion(request, true)
                                            : _review(request, true))),
                              ]),
                          ])),
                    ),
                ]);
          },
        )
      ]));
}
