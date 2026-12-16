import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/muskl_button.dart';
import '../core/widgets/muskl_card.dart';
import '../core/widgets/exercise_preview.dart';
import '../core/widgets/muskl_text_field.dart';
import '../core/widgets/password_strength.dart';
import '../core/widgets/profile_photo_avatar.dart';
import '../main.dart';
import 'auth/auth_models.dart';

const _goals = ['Bajar de peso', 'Masa muscular', 'Resistencia', 'Fuerza'];
const _trainerSpecialties = [
  'Fuerza',
  'Hipertrofia',
  'Pérdida de peso',
  'Resistencia',
  'Entrenamiento funcional',
  'Movilidad',
  'Acondicionamiento físico',
];

Widget _registrationRoleOption({
  required String role,
  required String description,
  required IconData icon,
  required bool selected,
  required VoidCallback onTap,
}) =>
    Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.red.withValues(alpha: .12)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.red : AppColors.surfaceHigh,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? AppColors.red : AppColors.textMuted),
              const SizedBox(height: 7),
              Text(role,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textMuted, fontSize: 10, height: 1.2)),
            ],
          ),
        ),
      ),
    );

Widget _profileDetail(String label, String value, {IconData? icon}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.accent, size: 20),
          const SizedBox(width: 11),
        ],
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
            Text(value.isEmpty ? 'Sin información' : value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
const _goalIcons = {
  'Bajar de peso': Icons.local_fire_department_outlined,
  'Masa muscular': Icons.fitness_center,
  'Resistencia': Icons.directions_run,
  'Fuerza': Icons.bolt,
};

Map<int, List<Map<String, dynamic>>> _groupExercises(
    List<Map<String, dynamic>> exercises) {
  final grouped = <int, List<Map<String, dynamic>>>{};
  for (final exercise in exercises) {
    final day = int.tryParse(exercise['day_number'].toString()) ?? 1;
    grouped.putIfAbsent(day, () => []).add(exercise);
  }
  return grouped;
}

String _weekdayName(int day) => [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo'
    ][day - 1];

Widget _phaseExerciseCard(BuildContext context, Map<String, dynamic> exercise) {
  final mediaUrl = (exercise['media_url'] ?? '').toString();
  final mediaMime = (exercise['media_mime'] ?? '').toString();
  final hasImage = mediaUrl.isNotEmpty && !mediaMime.startsWith('video/');
  return MusklCard(
    padding: const EdgeInsets.all(9),
    onTap: () => openExercisePreview(context, exercise),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          width: double.infinity,
          height: 88,
          child: hasImage
              ? Image.network(mediaUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                      color: AppColors.surface,
                      alignment: Alignment.center,
                      child: const Icon(Icons.fitness_center,
                          color: AppColors.red, size: 28)))
              : Container(
                  color: AppColors.surface,
                  alignment: Alignment.center,
                  child: Icon(
                    mediaUrl.isNotEmpty && mediaMime.startsWith('video/')
                        ? Icons.play_circle_outline
                        : Icons.fitness_center,
                    color: AppColors.red,
                    size: 30,
                  ),
                ),
        ),
      ),
      const SizedBox(height: 7),
      Text(exercise['name'].toString(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
      const SizedBox(height: 7),
      Row(children: [
        _phaseExerciseMetric('SERIES', '${exercise['sets'] ?? '—'}'),
        const SizedBox(width: 5),
        _phaseExerciseMetric('REPS', '${exercise['reps'] ?? '—'}'),
        const SizedBox(width: 5),
        _phaseExerciseMetric('DESCANSO', '${exercise['rest_seconds'] ?? '—'}s'),
      ]),
    ]),
  );
}

Widget _phaseExerciseMetric(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 7,
                  fontWeight: FontWeight.w800)),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        ]),
      ),
    );

class _GroupMemberFields {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  DateTime? birthDate;

  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
  }
}

String _formatBirthDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

Widget _birthDateInput(BuildContext context,
        {required DateTime? value,
        required VoidCallback onTap,
        String label = 'Fecha de nacimiento *'}) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.cake_outlined),
          suffixIcon: const Icon(Icons.calendar_month_outlined),
        ),
        child: Text(
            value == null ? 'Selecciona la fecha' : _formatBirthDate(value)),
      ),
    );

class PrototypePage extends StatelessWidget {
  const PrototypePage(
      {super.key,
      required this.title,
      required this.child,
      this.step,
      this.onBack,
      this.backWithinFlow = false});
  final String title;
  final Widget child;
  final String? step;
  final VoidCallback? onBack;
  final bool backWithinFlow;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !backWithinFlow,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && backWithinFlow) onBack?.call();
        },
        child: Scaffold(
          appBar: AppBar(
              title: Text(title.toUpperCase()),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: backWithinFlow
                    ? onBack
                    : context.canPop()
                        ? () => context.pop()
                        : null,
              )),
          body: SafeArea(
              child: ListView(padding: const EdgeInsets.all(20), children: [
            if (step != null) ...[
              Text(step!,
                  style: TextStyle(
                      color: AppColors.accent, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
            ],
            child,
          ])),
        ),
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.initialRole = 'Cliente',
    this.initialEmail = '',
    this.initialName = '',
  });
  final String initialRole;
  final String initialEmail;
  final String initialName;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _memberNumber = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _invite = TextEditingController();
  String? _certName;
  Uint8List? _certBytes;
  Uint8List? _profilePhotoBytes;
  String? _profilePhotoMime;
  final Set<String> _selectedSpecialties = {};
  bool _loading = false;
  String? _error;
  DateTime? _birthDate;
  List<Map<String, dynamic>> _registryMatches = [];
  String? _memberRegistryId;
  String? _memberPaymentDueOn;
  bool _memberLookupDone = false;
  bool _memberLookupLoading = false;
  bool _privacyAccepted = false;
  late String _role;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    _email.text = widget.initialEmail;
    final names = widget.initialName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (names.isNotEmpty) _name.text = names.first;
    if (names.length > 1) _lastName.text = names.skip(1).join(' ');
  }

  @override
  void dispose() {
    _name.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _memberNumber.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _invite.dispose();
    super.dispose();
  }

  Future<void> _pickCertification() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final selected = result.files.single;
    if (selected.size > 10 * 1024 * 1024 || selected.bytes == null) {
      setState(() => _error = 'El archivo debe pesar hasta 10 MB.');
      return;
    }
    setState(() {
      _certName = selected.name;
      _certBytes = selected.bytes;
      _error = null;
    });
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Selecciona tu fecha de nacimiento',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = picked;
        _error = null;
      });
    }
  }

  Future<void> _lookupMemberNumber() async {
    final number = _memberNumber.text.trim();
    if (number.isEmpty) {
      setState(() => _error = 'Escribe tu número de socio primero.');
      return;
    }
    setState(() {
      _memberLookupLoading = true;
      _memberLookupDone = false;
      _registryMatches = [];
      _memberRegistryId = null;
      _memberPaymentDueOn = null;
      _error = null;
    });
    try {
      final result =
          await authController.lookupMemberNumber(memberNumber: number);
      final matches = (result['members'] as List? ?? const [])
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        _registryMatches = matches;
        _memberLookupDone = true;
        _memberLookupLoading = false;
      });
      if (matches.isEmpty) {
        return;
      }
      if (matches.length == 1) {
        _applyRegistryMember(matches.first);
        return;
      }
      final selected = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Selecciona tu ficha de socio'),
          children: matches
              .map((member) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, member),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                          '${member['first_name']} ${member['last_name']}'),
                      subtitle: Text(
                          'Nacimiento ${member['birth_date']} · ${member['registered'] == true ? 'Cuenta ya vinculada' : 'Pendiente de registro'}'),
                    ),
                  ))
              .toList(),
        ),
      );
      if (selected != null && mounted) _applyRegistryMember(selected);
    } catch (error) {
      if (mounted) {
        setState(() {
          _memberLookupLoading = false;
          _error = error.toString().replaceFirst('AuthException: ', '');
        });
      }
    }
  }

  void _applyRegistryMember(Map<String, dynamic> member) {
    if (member['registered'] == true) {
      setState(() => _error =
          'Esta ficha ya tiene una cuenta. Inicia sesión o recupera la contraseña.');
      return;
    }
    final birthDate = DateTime.tryParse(member['birth_date']?.toString() ?? '');
    setState(() {
      _memberRegistryId = member['registry_id']?.toString();
      _memberPaymentDueOn = member['payment_due_on']?.toString();
      _name.text = member['first_name']?.toString() ?? '';
      _lastName.text = member['last_name']?.toString() ?? '';
      _phone.text = member['phone']?.toString() ?? '';
      _birthDate = birthDate;
      _error = null;
    });
  }

  void _registerAnotherGroupMember() {
    setState(() {
      _memberRegistryId = null;
      _memberPaymentDueOn = null;
      _name.clear();
      _lastName.clear();
      _birthDate = null;
      _error = null;
    });
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final selected = await pickProfilePhoto(context);
      if (!mounted || selected == null) return;
      setState(() {
        _profilePhotoBytes = selected.bytes;
        _profilePhotoMime = selected.mimeType;
        _error = null;
      });
    } catch (e) {
      if (mounted)
        setState(
            () => _error = e.toString().replaceFirst('FormatException: ', ''));
    }
  }

  String? _passwordValidationMessage(String password) {
    final missing = <String>[
      if (password.length < 8) 'mínimo 8 caracteres',
      if (!RegExp(r'[A-Z]').hasMatch(password)) 'una mayúscula',
      if (!RegExp(r'[a-z]').hasMatch(password)) 'una minúscula',
      if (!RegExp(r'\d').hasMatch(password)) 'un número',
      if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(password)) 'un carácter especial',
    ];
    return missing.isEmpty ? null : 'Agrega ${missing.join(', ')}.';
  }

  Map<String, String> _validateRegistrationFields() {
    final errors = <String, String>{};
    if (_role == 'Cliente' && _memberNumber.text.trim().isEmpty) {
      errors['member_number'] = 'Escribe tu número de socio.';
    }
    if (_name.text.trim().isEmpty) errors['name'] = 'Escribe tu nombre.';
    if (_lastName.text.trim().isEmpty) {
      errors['last_name'] = 'Escribe tu apellido.';
    }
    final email = _email.text.trim();
    if (email.isEmpty) {
      errors['email'] = 'Escribe tu correo electrónico.';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      errors['email'] = 'Revisa el formato del correo.';
    }
    final passwordError = _passwordValidationMessage(_password.text);
    if (passwordError != null) errors['password'] = passwordError;
    if (_confirmPassword.text.isEmpty) {
      errors['confirm_password'] = 'Confirma tu contraseña.';
    } else if (_password.text != _confirmPassword.text) {
      errors['confirm_password'] = 'Las contraseñas no coinciden.';
    }
    if (_role == 'Cliente' && _birthDate == null) {
      errors['birth_date'] = 'Selecciona tu fecha de nacimiento.';
    }
    if (_role == 'Entrenador' && _selectedSpecialties.isEmpty) {
      errors['specialties'] = 'Selecciona al menos una especialidad.';
    }
    if (_role == 'Admin' && _invite.text.trim().isEmpty) {
      errors['invite'] = 'Escribe el token de invitación admin.';
    }
    return errors;
  }

  void _fieldChanged(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() {
        _fieldErrors.remove(key);
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_privacyAccepted) {
      setState(
          () => _error = 'Lee y acepta el aviso de privacidad para continuar.');
      return;
    }
    if (_role == 'Cliente') {
      if (_memberNumber.text.trim().isEmpty) {
        setState(() => _fieldErrors = {
              ..._fieldErrors,
              'member_number': 'Escribe tu número de socio.',
            });
        return;
      }
      if (!_memberLookupDone) {
        await _lookupMemberNumber();
        if (!mounted || _error != null || !_memberLookupDone) return;
      }
    }
    final validationErrors = _validateRegistrationFields();
    if (validationErrors.isNotEmpty) {
      setState(() {
        _fieldErrors = validationErrors;
        _error = null;
      });
      return;
    }
    final email = _email.text.trim();
    if (_role == 'Cliente' && !_memberLookupDone) {
      setState(
          () => _error = 'No pudimos validar tu número. Inténtalo otra vez.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final first = _name.text.trim();
      final last = _lastName.text.trim();
      final normalizedEmail = email.toLowerCase();
      final phone = _phone.text.trim().isEmpty ? null : _phone.text.trim();
      var registrationEmailSent = true;
      if (_role == 'Cliente') {
        registrationEmailSent = await authController.registerClient(
            firstName: first,
            lastName: last,
            email: normalizedEmail,
            phone: phone,
            memberNumber: _memberNumber.text.trim(),
            memberRegistryId: _memberRegistryId,
            birthDate: _birthDate!,
            password: _password.text,
            profilePhotoBytes: _profilePhotoBytes,
            profilePhotoMime: _profilePhotoMime);
      } else if (_role == 'Entrenador') {
        await authController.repository.registerTrainer(
            firstName: first,
            lastName: last,
            email: normalizedEmail,
            phone: phone,
            password: _password.text,
            specialty: _selectedSpecialties.join(' · '),
            certificationName: _certName,
            certificationBytes: _certBytes,
            profilePhotoBytes: _profilePhotoBytes,
            profilePhotoMime: _profilePhotoMime);
      } else {
        await authController.repository.registerAdmin(
            firstName: first,
            lastName: last,
            email: normalizedEmail,
            phone: phone,
            password: _password.text,
            inviteToken: _invite.text.trim(),
            profilePhotoBytes: _profilePhotoBytes,
            profilePhotoMime: _profilePhotoMime);
      }
      if (mounted) {
        context.go(Uri(path: '/verify-email', queryParameters: {
          'email': normalizedEmail,
          if (!registrationEmailSent) 'email_sent': 'false',
        }).toString());
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted)
        setState(() => _error =
            'No se pudo enviar el registro. Revisa la conexión e intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Crear cuenta',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MusklCard(
            child: Row(children: [
          Icon(Icons.shield_outlined, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
              child: Text(_role == 'Cliente'
                  ? 'Crea tu cuenta de socio. Después eliges membresía y preferencias para tu rutina.'
                  : 'Completa tus datos para continuar con el registro.')),
        ])),
        const SizedBox(height: 14),
        Align(
            alignment: Alignment.centerLeft,
            child: Text('ELIGE TU TIPO DE CUENTA',
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1))),
        const SizedBox(height: 8),
        Row(children: [
          _registrationRoleOption(
            role: 'Cliente',
            description: 'Entrena y registra tu avance',
            icon: Icons.person_outline,
            selected: _role == 'Cliente',
            onTap: () => setState(() {
              _role = 'Cliente';
              _fieldErrors.clear();
              _error = null;
            }),
          ),
          const SizedBox(width: 7),
          _registrationRoleOption(
            role: 'Entrenador',
            description: 'Administra rutinas y clientes',
            icon: Icons.fitness_center,
            selected: _role == 'Entrenador',
            onTap: () => setState(() {
              _role = 'Entrenador';
              _fieldErrors.clear();
              _error = null;
            }),
          ),
          const SizedBox(width: 7),
          _registrationRoleOption(
            role: 'Administrador',
            description: 'Requiere invitación',
            icon: Icons.admin_panel_settings_outlined,
            selected: _role == 'Admin',
            onTap: () => setState(() {
              _role = 'Admin';
              _fieldErrors.clear();
              _error = null;
            }),
          ),
        ]),
        const SizedBox(height: 14),
        MusklCard(
            child: Column(children: [
          ProfilePhotoAvatar(
              image: _profilePhotoBytes == null
                  ? null
                  : MemoryImage(_profilePhotoBytes!),
              onEdit: _loading ? () {} : _pickProfilePhoto,
              radius: 42,
              name: '${_name.text} ${_lastName.text}'),
          const SizedBox(height: 8),
          const Text('Foto de perfil · opcional'),
        ])),
        const SizedBox(height: 14),
        if (_role == 'Cliente') ...[
          MusklTextField(
              label: 'Número de socio *',
              controller: _memberNumber,
              icon: Icons.badge_outlined,
              errorText: _fieldErrors['member_number'],
              onChanged: (_) => setState(() {
                    _memberLookupDone = false;
                    _memberRegistryId = null;
                    _memberPaymentDueOn = null;
                    _registryMatches = [];
                    _error = null;
                    _fieldErrors.remove('member_number');
                  })),
          const SizedBox(height: 6),
          Text(
            _memberLookupLoading
                ? 'Validando tu número…'
                : 'Lo validaremos al continuar.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          if (_memberLookupDone && _registryMatches.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child:
                  Text('Número nuevo: completa tus datos para crear tu ficha.'),
            ),
          if (_memberRegistryId != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Ficha encontrada.'),
            ),
          if (_memberRegistryId != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                  'Fecha de pago: ${_memberPaymentDueOn ?? 'pendiente de captura'}'),
            ),
          if (_registryMatches.isNotEmpty && _memberRegistryId == null)
            TextButton.icon(
              onPressed: _registerAnotherGroupMember,
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Soy otro integrante que comparte este número'),
            ),
          const SizedBox(height: 14),
        ],
        MusklTextField(
            label: 'Nombre',
            controller: _name,
            icon: Icons.person_outline,
            errorText: _fieldErrors['name'],
            onChanged: (_) => _fieldChanged('name'),
            readOnly: _memberRegistryId != null),
        const SizedBox(height: 14),
        MusklTextField(
            label: 'Apellido',
            controller: _lastName,
            icon: Icons.person_outline,
            errorText: _fieldErrors['last_name'],
            onChanged: (_) => _fieldChanged('last_name'),
            readOnly: _memberRegistryId != null),
        const SizedBox(height: 14),
        MusklTextField(
            label: 'Correo electrónico *',
            controller: _email,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            errorText: _fieldErrors['email'],
            onChanged: (_) => _fieldChanged('email')),
        const SizedBox(height: 14),
        MusklTextField(
            label: 'Teléfono (opcional)',
            controller: _phone,
            icon: Icons.phone_outlined,
            hint: '+52 55 1234 5678',
            keyboardType: TextInputType.phone),
        if (_role == 'Cliente') ...[
          const SizedBox(height: 14),
          _birthDateInput(context,
              value: _birthDate,
              onTap: _loading || _memberRegistryId != null
                  ? () {}
                  : _pickBirthDate),
          if (_fieldErrors['birth_date'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(_fieldErrors['birth_date']!,
                  style:
                      const TextStyle(color: AppColors.danger, fontSize: 12)),
            ),
        ],
        const SizedBox(height: 14),
        if (_role == 'Entrenador') ...[
          MusklCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('ESPECIALIDADES',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const Text('Selecciona una o varias'),
                if (_fieldErrors['specialties'] != null)
                  Text(_fieldErrors['specialties']!,
                      style: const TextStyle(color: AppColors.danger)),
                const Divider(),
                for (final specialty in _trainerSpecialties)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(specialty),
                    value: _selectedSpecialties.contains(specialty),
                    onChanged: _loading
                        ? null
                        : (selected) => setState(() {
                              if (selected == true) {
                                _selectedSpecialties.add(specialty);
                              } else {
                                _selectedSpecialties.remove(specialty);
                              }
                              if (_selectedSpecialties.isNotEmpty) {
                                _fieldErrors.remove('specialties');
                              }
                            }),
                  ),
              ])),
          const SizedBox(height: 14),
          OutlinedButton.icon(
              onPressed: _loading ? null : _pickCertification,
              icon: const Icon(Icons.upload_file),
              label: Text(_certName ?? 'Adjuntar certificación (opcional)')),
          const SizedBox(height: 14),
        ],
        if (_role == 'Admin') ...[
          MusklTextField(
              label: 'Token de invitación admin',
              controller: _invite,
              icon: Icons.key,
              errorText: _fieldErrors['invite'],
              onChanged: (_) => _fieldChanged('invite')),
          const SizedBox(height: 14),
        ],
        MusklTextField(
            label: 'Contraseña segura',
            controller: _password,
            icon: Icons.lock_outline,
            obscure: true,
            errorText: _fieldErrors['password'],
            onChanged: (_) {
              setState(() {
                _fieldErrors.remove('password');
                if (_confirmPassword.text.isNotEmpty) {
                  _fieldErrors.remove('confirm_password');
                }
              });
            }),
        const SizedBox(height: 8),
        PasswordStrength(password: _password.text),
        const SizedBox(height: 14),
        MusklTextField(
            label: 'Confirmar contraseña',
            controller: _confirmPassword,
            icon: Icons.lock_outline,
            obscure: true,
            errorText: _fieldErrors['confirm_password'],
            onChanged: (_) => _fieldChanged('confirm_password')),
        const SizedBox(height: 10),
        MusklCard(
          child: Row(children: [
            Icon(
              _privacyAccepted
                  ? Icons.verified_user_outlined
                  : Icons.privacy_tip_outlined,
              color: _privacyAccepted ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_privacyAccepted
                  ? 'Aviso de privacidad leído y aceptado.'
                  : 'Antes de crear tu cuenta, revisa cómo usamos tus datos.'),
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () async {
                      final accepted = await context.push<bool>('/privacy');
                      if (mounted && accepted == true) {
                        setState(() {
                          _privacyAccepted = true;
                          _error = null;
                        });
                      }
                    },
              child: Text(_privacyAccepted ? 'Ver' : 'Leer'),
            ),
          ]),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.danger)),
        ],
        const SizedBox(height: 22),
        MusklButton(
            label: _loading
                ? 'Enviando...'
                : _role == 'Cliente'
                    ? 'Crear cuenta'
                    : 'Enviar solicitud',
            icon: Icons.arrow_forward,
            loading: _loading,
            onPressed: _submit),
      ]));
}

class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  Widget _section(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: MusklCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(body, style: TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => PrototypePage(
        title: 'Aviso de privacidad',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MusklCard(
              child: Text(
                  'MUSKL usa tus datos para crear y administrar tu cuenta, mostrar tu rutina y registrar tu actividad en el gimnasio.'),
            ),
            _section(
              'Datos que usamos',
              'Nombre, correo, teléfono, fecha de nacimiento, número de socio, foto de perfil y datos de rutina, asistencia y membresía que se registren en tu cuenta.',
            ),
            _section(
              'Para qué se usan',
              'Para identificar tu cuenta, vincularte con el gimnasio y tu entrenador, mostrarte tus planes y rutinas, registrar avances y enviarte avisos que puedes configurar.',
            ),
            _section(
              'Permisos del teléfono',
              'Al abrir MUSKL se solicitan ubicación y cámara para continuar. Actualmente MUSKL no registra ni almacena tu ubicación. La cámara se usa si eliges tomar una foto de perfil y la galería se abre con el selector del teléfono. Las notificaciones son opcionales.',
            ),
            _section(
              'Almacenamiento y control',
              'Los datos se guardan en los servicios que permiten operar MUSKL y el gimnasio. Puedes revisar y editar los datos disponibles desde Perfil, cambiar tus preferencias de notificaciones y solicitar la eliminación de tu cuenta desde la app.',
            ),
            _section(
              'Dudas o solicitudes',
              'Contacta al administrador de tu gimnasio desde los datos de contacto que aparecen en tu perfil para pedir información, corrección o eliminación de tus datos.',
            ),
            const SizedBox(height: 4),
            MusklButton(
              label: 'Leí el aviso y continuar',
              icon: Icons.check,
              onPressed: () => context.pop(true),
            ),
          ],
        ),
      );
}

class ChoiceScreen extends StatefulWidget {
  const ChoiceScreen(
      {super.key,
      required this.title,
      required this.step,
      required this.options,
      required this.next});
  final String title, step, next;
  final List<String> options;
  @override
  State<ChoiceScreen> createState() => _ChoiceScreenState();
}

class _ChoiceScreenState extends State<ChoiceScreen> {
  String? choice;
  @override
  Widget build(BuildContext context) => PrototypePage(
      title: widget.title,
      step: widget.step,
      child: Column(children: [
        for (final option in widget.options)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => choice = option),
                child: MusklCard(
                    child: Row(children: [
                  Expanded(
                      child: Text(option,
                          style: Theme.of(context).textTheme.titleMedium)),
                  Icon(
                      choice == option
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: choice == option
                          ? AppColors.accent
                          : AppColors.textMuted)
                ])),
              )),
        const SizedBox(height: 12),
        MusklButton(
            label: 'Continuar',
            icon: Icons.arrow_forward,
            onPressed: choice == null ? null : () => context.go(widget.next)),
      ]));
}

class AdminMembersScreen extends StatelessWidget {
  const AdminMembersScreen({super.key});
  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Usuarios',
      child: Column(children: [
        for (final item in [
          ('MSK-0142', 'Diego Ramírez', 'Activo'),
          ('MSK-0198', 'Ana López', 'Baja · 07 oct 2026')
        ])
          Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                  onTap: () => context.push(item.$3.startsWith('Baja')
                      ? '/admin/member?deactivated=true'
                      : '/admin/member'),
                  child: MusklCard(
                      child: Row(children: [
                    Icon(Icons.person_outline, color: AppColors.accent),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(item.$2,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('${item.$1} · ${item.$3}',
                              style: TextStyle(color: AppColors.textMuted))
                        ])),
                    const Icon(Icons.chevron_right)
                  ])))),
        const SizedBox(height: 8),
        MusklButton(
            label: 'Cerrar sesión',
            style: MusklButtonStyle.secondary,
            onPressed: authController.signOut),
      ]));
}

class AdminMemberDetailScreen extends StatefulWidget {
  const AdminMemberDetailScreen(
      {super.key,
      this.deactivated = false,
      this.userId,
      this.memberNumber = '',
      this.name = 'Socio',
      this.email = '',
      this.phone = '',
      this.plan = '',
      this.membershipEndsOn = '',
      this.role = 'client',
      this.status = 'active',
      this.deactivatedBy = '',
      this.trainerId = '',
      this.trainerName = '',
      this.profilePhotoUrl = '',
      this.trainerReassignmentRequired = false,
      this.reactivationUntil = ''});
  final bool deactivated;
  final String? userId;
  final String memberNumber,
      name,
      email,
      phone,
      plan,
      membershipEndsOn,
      role,
      status,
      deactivatedBy,
      trainerId,
      trainerName,
      profilePhotoUrl,
      reactivationUntil;
  final bool trainerReassignmentRequired;

  @override
  State<AdminMemberDetailScreen> createState() =>
      _AdminMemberDetailScreenState();
}

class _AdminMemberDetailScreenState extends State<AdminMemberDetailScreen> {
  bool _assigningTrainer = false;
  bool _registeringPayment = false;
  late String _displayPlan;
  late String _displayMembershipEndsOn;

  @override
  void initState() {
    super.initState();
    _displayPlan = widget.plan;
    _displayMembershipEndsOn = widget.membershipEndsOn;
  }

  Future<void> _registerManualPayment() async {
    if (widget.userId == null ||
        widget.userId!.isEmpty ||
        _registeringPayment) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se encontró la cuenta de este socio.')));
      return;
    }
    setState(() => _registeringPayment = true);
    try {
      final plans = (await authController.adminPlans())
          .where((plan) =>
              plan['active'] == true &&
              plan['duration_days'] != null &&
              plan['price_mxn'] != null)
          .toList();
      if (!mounted) return;
      if (plans.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No hay planes activos para renovar la membresía.')));
        return;
      }
      final plan = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(title: Text('SELECCIONA EL PLAN PAGADO')),
              for (final option in plans)
                ListTile(
                  leading:
                      const Icon(Icons.card_membership, color: AppColors.red),
                  title: Text(option['name'].toString()),
                  subtitle: Text(
                      '\$${option['price_mxn']} MXN · ${option['duration_days']} días'),
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
            ],
          ),
        ),
      );
      if (plan == null || !mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('¿Confirmar pago recibido?'),
          content: Text(
            'Se registrará un pago manual de \$${plan['price_mxn']} MXN para el plan ${plan['name']} y se renovará la membresía por ${plan['duration_days']} días. Continúa solo si ya recibiste el pago.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sí, pago recibido'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final payment = await authController.recordAdminMembershipPayment(
        clientId: widget.userId!,
        planId: plan['id'].toString(),
      );
      if (!mounted) return;
      setState(() {
        _displayPlan =
            payment['plan_name']?.toString() ?? plan['name'].toString();
        _displayMembershipEndsOn =
            payment['membership_ends_on']?.toString() ?? '';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Pago registrado. Nueva fecha de vencimiento: ${_displayMembershipEndsOn.isEmpty ? '—' : _membershipExpiryLabel(_displayMembershipEndsOn)}.'),
      ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudo registrar el pago: $error')));
      }
    } finally {
      if (mounted) setState(() => _registeringPayment = false);
    }
  }

  Future<void> _assignTrainer() async {
    final clientId = widget.userId;
    if (clientId == null || clientId.isEmpty || _assigningTrainer) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se encontró el identificador del socio.')));
      return;
    }
    setState(() => _assigningTrainer = true);
    try {
      final trainers =
          await authController.adminUsers(role: 'trainer', status: 'active');
      if (!mounted) return;
      if (trainers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Primero debe haber un entrenador aprobado.')));
        return;
      }
      final trainer = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(title: Text('ASIGNAR ENTRENADOR')),
              for (final option in trainers)
                ListTile(
                  leading: const Icon(Icons.fitness_center),
                  title: Text('${option['first_name']} ${option['last_name']}'),
                  subtitle: Text(option['specialty']?.toString() ?? ''),
                  trailing: option['id'].toString() == widget.trainerId
                      ? const Icon(Icons.check_circle, color: AppColors.red)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
            ],
          ),
        ),
      );
      if (trainer == null || !mounted) return;
      if (trainer['id'].toString() == widget.trainerId) return;
      await authController.reassignClientTrainer(
          clientId: clientId, trainerId: trainer['id'].toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Socio asignado a ${trainer['first_name']} ${trainer['last_name']}.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('No se pudo asignar el entrenador: $error')));
      }
    } finally {
      if (mounted) setState(() => _assigningTrainer = false);
    }
  }

  Future<void> _deactivateMember() async {
    final changed = await context
        .push<bool>(Uri(path: '/admin/deactivate', queryParameters: {
      'member': widget.memberNumber,
      'id': widget.userId ?? '',
      'name': widget.name,
      'role': widget.role,
    }).toString());
    if (changed == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => PrototypePage(
      title: widget.role == 'trainer'
          ? 'Detalle de entrenador'
          : 'Detalle de socio',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MusklCard(
          child: Row(children: [
            ProfilePhotoAvatar(
              radius: 38,
              image: widget.profilePhotoUrl.isEmpty
                  ? null
                  : NetworkImage(widget.profilePhotoUrl),
              name: widget.name,
              allowEdit: false,
              onEdit: () {},
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(
                    widget.role == 'trainer' ? 'ENTRENADOR' : 'SOCIO',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        _profileDetailGroup('CUENTA', [
          if (widget.memberNumber.isNotEmpty)
            Row(children: [
              Expanded(
                child: _profileDetail('Número de socio', widget.memberNumber,
                    icon: Icons.badge_outlined),
              ),
              if (!widget.deactivated &&
                  (widget.role == 'client' || widget.role == 'trainer'))
                IconButton.filledTonal(
                  tooltip:
                      'Dar de baja ${widget.role == 'trainer' ? 'al entrenador' : 'al socio'}',
                  onPressed: _deactivateMember,
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.red,
                    backgroundColor: AppColors.red.withValues(alpha: .12),
                  ),
                  icon: const Icon(Icons.person_off_outlined),
                ),
            ]),
          if (widget.memberNumber.isNotEmpty) ...[
            _profileDetail(
                'Estado',
                widget.deactivated
                    ? 'Baja'
                    : widget.status == 'pending'
                        ? 'En revisión'
                        : widget.status == 'rejected'
                            ? 'Rechazado'
                            : 'Activo',
                icon: Icons.verified_user_outlined),
          ] else ...[
            Row(children: [
              Expanded(
                child: _profileDetail(
                    'Estado',
                    widget.deactivated
                        ? 'Baja'
                        : widget.status == 'pending'
                            ? 'En revisión'
                            : widget.status == 'rejected'
                                ? 'Rechazado'
                                : 'Activo',
                    icon: Icons.verified_user_outlined),
              ),
              if (!widget.deactivated &&
                  (widget.role == 'client' || widget.role == 'trainer'))
                IconButton.filledTonal(
                  tooltip:
                      'Dar de baja ${widget.role == 'trainer' ? 'al entrenador' : 'al socio'}',
                  onPressed: _deactivateMember,
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.red,
                    backgroundColor: AppColors.red.withValues(alpha: .12),
                  ),
                  icon: const Icon(Icons.person_off_outlined),
                ),
            ]),
          ],
        ]),
        if (widget.role == 'client')
          _profileDetailGroup('MEMBRESÍA', [
            _profileDetail('Plan',
                _displayPlan.isEmpty ? 'Sin plan registrado' : _displayPlan,
                icon: Icons.card_membership),
            _profileDetail(
                'Vencimiento', _membershipExpiryLabel(_displayMembershipEndsOn),
                icon: Icons.event_available_outlined),
          ]),
        if (widget.role == 'client' && !widget.deactivated) ...[
          const SizedBox(height: 12),
          MusklButton(
            label: _registeringPayment
                ? 'Registrando pago…'
                : 'Registrar pago recibido',
            icon: Icons.payments_outlined,
            loading: _registeringPayment,
            onPressed: _registeringPayment ? null : _registerManualPayment,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              'Registro manual por ahora. Al confirmar, se guardará el pago y se actualizará el vencimiento.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ),
        ],
        _profileDetailGroup('CONTACTO', [
          _profileDetail('Correo electrónico', widget.email,
              icon: Icons.mail_outline),
          _profileDetail('Teléfono', widget.phone, icon: Icons.phone_outlined),
        ]),
        if (widget.role == 'client')
          _profileDetailGroup('ENTRENAMIENTO', [
            _profileDetail(
                'Entrenador',
                widget.trainerName.isEmpty
                    ? 'Sin entrenador asignado'
                    : widget.trainerName,
                icon: Icons.fitness_center),
          ]),
        if (widget.deactivatedBy.isNotEmpty || widget.deactivated)
          _profileDetailGroup('BAJA', [
            if (widget.deactivatedBy.isNotEmpty)
              _profileDetail('Registrada por', widget.deactivatedBy,
                  icon: Icons.person_off_outlined),
            if (widget.deactivated)
              _profileDetail(
                  'Reactivación disponible hasta',
                  widget.reactivationUntil.isEmpty
                      ? '—'
                      : widget.reactivationUntil.substring(0, 10),
                  icon: Icons.event_outlined),
          ]),
        const SizedBox(height: 16),
        if (!widget.deactivated &&
            (widget.role == 'client' || widget.role == 'trainer')) ...[
          if (widget.role == 'client' && widget.trainerReassignmentRequired)
            MusklButton(
                label: 'Reasignar entrenador',
                icon: Icons.fitness_center,
                loading: _assigningTrainer,
                onPressed: _assigningTrainer ? null : _assignTrainer),
          if (widget.role == 'client' && widget.trainerReassignmentRequired)
            const SizedBox(height: 10),
        ],
        if (widget.deactivated)
          MusklButton(
              label:
                  'Reactivar ${widget.role == 'trainer' ? 'entrenador' : 'socio'}',
              icon: Icons.person_add_alt,
              style: MusklButtonStyle.secondary,
              onPressed: () async {
                try {
                  await authController.repository.reactivateMember(
                      memberNumber: widget.memberNumber,
                      userId: widget.userId,
                      by: 'Admin MUSKL');
                  if (context.mounted) Navigator.of(context).pop(true);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('No se pudo reactivar: $e')));
                  }
                }
              }),
      ]));
}

String _membershipExpiryLabel(String value) {
  if (value.isEmpty) return 'Sin fecha registrada';
  final parts = value.split('-');
  if (parts.length != 3) return value;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2].substring(0, 2));
  if (year == null || month == null || day == null) return value;
  final expiry = DateTime(year, month, day);
  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final daysLeft = expiry.difference(todayDate).inDays;
  final formatted =
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  if (daysLeft < 0) return 'Vencida el $formatted';
  if (daysLeft == 0) return 'Vence hoy · $formatted';
  return 'Vence el $formatted · faltan $daysLeft días';
}

Widget _profileDetailGroup(String title, List<Widget> fields) {
  if (fields.isEmpty) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 7),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                  color: AppColors.red)),
        ),
        MusklCard(
          child: Column(
            children: [
              for (var i = 0; i < fields.length; i++) ...[
                if (i > 0) const Divider(height: 14),
                fields[i],
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class DeactivateMemberScreen extends StatefulWidget {
  const DeactivateMemberScreen(
      {super.key,
      this.memberNumber = '',
      this.userId,
      this.name = 'Diego Martínez',
      this.role = 'client'});
  final String memberNumber, name;
  final String role;
  final String? userId;
  @override
  State<DeactivateMemberScreen> createState() => _DeactivateMemberScreenState();
}

class _DeactivateMemberScreenState extends State<DeactivateMemberScreen> {
  String? reason;
  bool _saving = false;
  final note = TextEditingController();
  final reasons = [
    'Membresía vencida sin renovar',
    'Incumplimiento de reglas',
    'Solicitud del socio',
    'Otro'
  ];
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  String get _roleLabel => widget.role == 'trainer' ? 'entrenador' : 'socio';

  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Dar de baja al $_roleLabel',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MusklCard(
            child: Text('${widget.name.toUpperCase()} · ${widget.memberNumber}',
                style: const TextStyle(fontWeight: FontWeight.bold))),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Motivo'),
            items: reasons
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) => setState(() => reason = v)),
        const SizedBox(height: 14),
        MusklTextField(
            label: 'Nota (opcional)', controller: note, icon: Icons.notes),
        const SizedBox(height: 14),
        MusklCard(
            child: Text(
                widget.role == 'trainer'
                    ? 'El entrenador perderá acceso de inmediato. Sus clientes quedarán sin entrenador asignado para que el administrador pueda reasignarlos. Sus datos se eliminarán después de 30 días si no se reactiva.'
                    : 'El socio perderá acceso de inmediato. La cuenta y sus datos se eliminarán después de 30 días si no se reactiva.',
                style: TextStyle(color: AppColors.danger))),
        MusklButton(
            label: _saving ? 'Procesando…' : 'Confirmar baja',
            style: MusklButtonStyle.primary,
            loading: _saving,
            onPressed: reason == null || _saving
                ? null
                : () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('¿Confirmas la baja?'),
                        content: Text(
                          'Se desactivará el acceso de ${widget.name} a MUSKL. '
                          '${widget.role == 'trainer' ? 'Sus clientes activos quedarán sin entrenador y podrán reasignarse después. ' : ''}'
                          'Podrás reactivar la cuenta durante 30 días; después se eliminarán sus datos. '
                          'Se intentará avisar al correo registrado.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => dialogContext.pop(false),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            onPressed: () => dialogContext.pop(true),
                            child: const Text('Sí, dar de baja'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true || !mounted) return;
                    setState(() => _saving = true);
                    try {
                      final detail = note.text.trim();
                      final channel = await authController.repository
                          .deactivateMember(
                              memberNumber: widget.memberNumber,
                              userId: widget.userId,
                              reason: detail.isEmpty
                                  ? reason!
                                  : '${reason!}: $detail',
                              by: 'Admin MUSKL',
                              at: DateTime.now());
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(channel == 'email'
                              ? 'Baja registrada. Aviso enviado al correo.'
                              : 'Baja registrada, pero no se pudo enviar el correo. Revisa la configuración de Brevo.'),
                        ));
                        context.pop(true);
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('No se pudo dar de baja: $e')));
                      }
                    } finally {
                      if (mounted) setState(() => _saving = false);
                    }
                  }),
        const SizedBox(height: 8),
        MusklButton(
            label: 'Cancelar',
            style: MusklButtonStyle.secondary,
            onPressed: () => context.pop()),
      ]));
}

class TrainerPhasesScreen extends StatefulWidget {
  const TrainerPhasesScreen({super.key, required this.routineId});
  final String routineId;

  @override
  State<TrainerPhasesScreen> createState() => _TrainerPhasesScreenState();
}

class _TrainerPhasesScreenState extends State<TrainerPhasesScreen> {
  late Future<Map<String, dynamic>> _routine;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() =>
      _routine = authController.trainerRoutine(routineId: widget.routineId);

  Future<void> _createPhase(Map<String, dynamic> data) async {
    if (data['phases'] is! List || (data['phases'] as List).isEmpty) return;
    final created = await context
        .push<bool>(Uri(path: '/trainer/routine/new', queryParameters: {
      'routine_id': widget.routineId,
    }).toString());
    if (created == true && mounted) setState(_reload);
  }

  Future<void> _publish(Map<String, dynamic> phase) async {
    setState(() => _saving = true);
    try {
      if (phase['phase_number'] == 1) {
        await authController.publishTrainerRoutine(routineId: widget.routineId);
      } else {
        await authController.publishTrainerPhase(
            routineId: widget.routineId, phaseId: phase['id'].toString());
      }
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Fase publicada.')));
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo publicar: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Fases de rutina',
      child: FutureBuilder<Map<String, dynamic>>(
        future: _routine,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text('No se pudieron cargar las fases: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger));
          final data = snapshot.data ?? {};
          final phases = (data['phases'] as List? ?? [])
              .map((phase) => Map<String, dynamic>.from(phase as Map))
              .toList();
          final exercises = (data['exercises'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
          final latest = phases.isEmpty ? null : phases.last;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final phase in phases)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MusklCard(
                          child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        title: Text('FASE ${phase['phase_number']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${phase['status'] == 'published' ? 'Publicada' : 'Borrador'} · Plan semanal'),
                        children: [
                          for (final dayGroup in _groupExercises(exercises
                                  .where((exercise) =>
                                      exercise['phase_number'] ==
                                      phase['phase_number'])
                                  .toList())
                              .entries)
                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: Text(_weekdayName(dayGroup.key)),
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
                                          for (final exercise in dayGroup.value)
                                            SizedBox(
                                              width: tileWidth,
                                              child: _phaseExerciseCard(
                                                  context, exercise),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 12),
                            child: OutlinedButton.icon(
                              onPressed: _saving
                                  ? null
                                  : () async {
                                      final changed = await context.push<bool>(
                                          Uri(
                                              path: '/trainer/routine/new',
                                              queryParameters: {
                                            'routine_id': widget.routineId,
                                            'phase_id': phase['id'].toString(),
                                          }).toString());
                                      if (changed == true && mounted) {
                                        setState(_reload);
                                      }
                                    },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar esta fase'),
                            ),
                          ),
                        ],
                      ))),
                if (_saving) const LinearProgressIndicator(),
                if (latest != null && latest['status'] != 'published')
                  MusklButton(
                      label: latest['phase_number'] == 1
                          ? 'Publicar rutina'
                          : 'Publicar fase',
                      icon: Icons.publish,
                      loading: _saving,
                      onPressed: _saving ? null : () => _publish(latest)),
                if (latest != null && latest['status'] == 'published')
                  MusklButton(
                      label: 'Crear fase siguiente',
                      icon: Icons.add,
                      onPressed: _saving ? null : () => _createPhase(data)),
              ]);
        },
      ));
}

class NewPhaseScreen extends StatefulWidget {
  const NewPhaseScreen({super.key});
  @override
  State<NewPhaseScreen> createState() => _NewPhaseScreenState();
}

class _NewPhaseScreenState extends State<NewPhaseScreen> {
  late Future<List<Map<String, dynamic>>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = authController.clientNotifications();
  }

  Future<void> _openRoutine(Map<String, dynamic>? notice) async {
    if (notice != null) {
      await authController.markClientNotificationRead(
          notificationId: notice['id'].toString());
    }
    if (mounted) context.go('/home/routine');
  }

  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Nueva fase disponible',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text('No se pudo cargar el aviso: ${snapshot.error}');
          final notice =
              (snapshot.data ?? []).isEmpty ? null : snapshot.data!.first;
          final payload = notice?['payload'] is Map
              ? Map<String, dynamic>.from(notice!['payload'] as Map)
              : <String, dynamic>{};
          return Column(children: [
            MusklCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      notice == null
                          ? 'SIN CAMBIOS NUEVOS'
                          : 'FASE ${payload['phase_number'] ?? 'NUEVA'} · 8 SEMANAS',
                      style: TextStyle(color: AppColors.accent)),
                  const SizedBox(height: 10),
                  Text(notice?['body']?.toString() ??
                      'No tienes una fase nueva por revisar.'),
                ])),
            const SizedBox(height: 18),
            MusklButton(
                label: 'Ver mi rutina', onPressed: () => _openRoutine(notice)),
          ]);
        },
      ));
}

class ClientProfileScreen extends StatelessWidget {
  const ClientProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Perfil',
      child: Column(children: [
        const MusklCard(
            child: Text(
                'Diego Ramírez · MSK-0142\n+52 55 1234 5678 · Ciudad de México')),
        const SizedBox(height: 16),
        MusklButton(
            label: 'Solicitar eliminación de mi cuenta',
            icon: Icons.delete_outline,
            style: MusklButtonStyle.primary,
            onPressed: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                        title: const Text('Solicitar eliminación'),
                        content: const Text(
                            'La solicitud se enviará al administrador del gimnasio.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancelar')),
                          TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Solicitud registrada en el prototipo.')));
                              },
                              child: const Text('Enviar solicitud'))
                        ]))),
      ]));
}

class HomePrototypeScreen extends StatelessWidget {
  const HomePrototypeScreen({super.key});
  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Inicio del socio',
      child: Column(children: [
        MusklCard(
            child: Column(children: [
          Text('NÚMERO DE SOCIO'),
          SizedBox(height: 8),
          Text('MSK-0142',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent)),
          Text('Racha: 4 semanas · Asistencias: 32')
        ])),
        const SizedBox(height: 12),
        MusklButton(
            label: 'Nueva fase disponible',
            icon: Icons.notifications_active_outlined,
            style: MusklButtonStyle.secondary,
            onPressed: () => context.push('/home/phase-available')),
        const SizedBox(height: 8),
        MusklButton(
            label: 'Ver perfil',
            onPressed: () => context.push('/home/profile')),
      ]));
}

class TrainerHomeScreen extends StatelessWidget {
  const TrainerHomeScreen({super.key});
  @override
  Widget build(BuildContext context) => PrototypePage(
      title: 'Panel del entrenador',
      child: Column(children: [
        const MusklCard(
            child:
                Text('Mis rutinas · Clientes · Alertas de rutinas por vencer')),
        const SizedBox(height: 14),
        MusklButton(
            label: 'Rutina de Diego · Ver fases',
            onPressed: () => context.push('/trainer/phases')),
        const SizedBox(height: 8),
        MusklButton(
            label: 'Cerrar sesión',
            style: MusklButtonStyle.secondary,
            onPressed: authController.signOut),
      ]));
}

class OnboardingStartScreen extends StatefulWidget {
  const OnboardingStartScreen({super.key});
  @override
  State<OnboardingStartScreen> createState() => _OnboardingStartScreenState();
}

class _OnboardingStartScreenState extends State<OnboardingStartScreen> {
  static const _draftStorage = FlutterSecureStorage();
  int _step = 0;
  bool _loading = true;
  bool _saving = false;
  bool _optionsFailed = false;
  String? _error;
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _trainers = [];
  String? _planId;
  String? _trainerId;
  String? _goal;
  String? _level;
  int? _days;
  int _selectedGroupSize = 1;
  final _weightKg = TextEditingController();
  final _heightCm = TextEditingController();
  final List<_GroupMemberFields> _groupMembers = [];
  bool _editingGroupMembers = false;
  bool _groupRegistered = false;
  final _limitations = TextEditingController();

  String? get _draftKey {
    final id = authController.session?.userId;
    return id == null ? null : 'muskl_onboarding_draft_$id';
  }

  @override
  void initState() {
    super.initState();
    _restoreDraft().then((_) {
      if (mounted) _loadOptions();
    });
  }

  Future<void> _restoreDraft() async {
    final key = _draftKey;
    if (key == null) return;
    try {
      final encoded = await _draftStorage.read(key: key);
      if (encoded == null || !mounted) return;
      final draft = Map<String, dynamic>.from(jsonDecode(encoded) as Map);
      setState(() {
        // Step 4 belonged to the old flow where clients chose their own
        // routine. Resume at the final profile step after upgrading.
        _step = (draft['step'] as num?)?.toInt().clamp(0, 3).toInt() ?? 0;
        _planId = draft['plan_id']?.toString();
        _trainerId = draft['trainer_id']?.toString();
        _goal = draft['goal']?.toString();
        _level = draft['level']?.toString();
        _days = (draft['days'] as num?)?.toInt();
        _selectedGroupSize =
            (draft['group_size'] as num?)?.toInt().clamp(1, 4).toInt() ?? 1;
        _weightKg.text = draft['weight_kg']?.toString() ?? '';
        _heightCm.text = draft['height_cm']?.toString() ?? '';
        _limitations.text = draft['limitations']?.toString() ?? '';
      });
    } catch (_) {
      await _draftStorage.delete(key: key);
    }
  }

  Future<void> _saveDraft() async {
    final key = _draftKey;
    if (key == null) return;
    await _draftStorage.write(
      key: key,
      value: jsonEncode({
        'step': _step,
        'plan_id': _planId,
        'trainer_id': _trainerId,
        'goal': _goal,
        'level': _level,
        'days': _days,
        'group_size': _selectedGroupSize,
        'weight_kg': _weightKg.text,
        'height_cm': _heightCm.text,
        'limitations': _limitations.text,
      }),
    );
  }

  Future<void> _goBack() async {
    if (_step > 0) {
      setState(() {
        _step--;
        _error = null;
      });
      await _saveDraft();
      return;
    }
    final shouldSignOut = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('SALIR DEL REGISTRO'),
              content: const Text(
                  'Tu perfil aún está incompleto. Puedes volver a iniciar sesión y continuar después.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Seguir aquí')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Cerrar sesión')),
              ],
            ));
    if (shouldSignOut == true) {
      await _saveDraft();
      await authController.signOut();
    }
  }

  @override
  void dispose() {
    _limitations.dispose();
    _weightKg.dispose();
    _heightCm.dispose();
    for (final member in _groupMembers) {
      member.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final data = await authController.clientOnboardingOptions();
      if (!mounted) return;
      setState(() {
        _plans = (data['plans'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _trainers = (data['trainers'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _trainerId ??= data['assigned_trainer_id']?.toString();
        final groupPlanId = data['group_plan_id']?.toString();
        if (groupPlanId != null) {
          _planId = groupPlanId;
          _groupRegistered = (data['group_member_count'] as num? ?? 1) > 1;
        }
        _loading = false;
        _optionsFailed = false;
        if (_plans.isEmpty) {
          _error =
              'El gimnasio todavía no tiene membresías activas. Contacta al administrador.';
        }
      });
    } on AuthException catch (e) {
      if (mounted)
        setState(() {
          _error = e.message;
          _loading = false;
          _optionsFailed = true;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _error = 'No se pudieron cargar los planes. Revisa la conexión.';
          _loading = false;
          _optionsFailed = true;
        });
    }
  }

  void _retryOptions() {
    setState(() {
      _loading = true;
      _optionsFailed = false;
      _error = null;
    });
    _loadOptions();
  }

  List<Map<String, dynamic>> get _plansForSelectedGroupSize =>
      _plans.where((plan) {
        final minSize = (plan['min_group_size'] as num?)?.toInt() ?? 1;
        final maxSize = (plan['max_group_size'] as num?)?.toInt() ?? 1;
        return minSize <= _selectedGroupSize && _selectedGroupSize <= maxSize;
      }).toList();

  Future<void> _continue() async {
    final weightKg = double.tryParse(_weightKg.text.replaceAll(',', '.'));
    final heightCm = _heightCm.text.trim().isEmpty
        ? null
        : double.tryParse(_heightCm.text.replaceAll(',', '.'));
    final valid = switch (_step) {
      0 => _planId != null,
      // Trainer selection is optional. A client can finish setup and request
      // one later from the dashboard when the gym has none available.
      1 => true,
      2 => _goal != null,
      3 => _level != null &&
          _days != null &&
          weightKg != null &&
          weightKg >= 20 &&
          weightKg <= 350 &&
          (_heightCm.text.trim().isEmpty ||
              (heightCm != null && heightCm >= 100 && heightCm <= 250)),
      _ => false,
    };
    if (!valid) {
      setState(() => _error = _step == 3
          ? 'Indica tu peso (20–350 kg) y, si agregas estatura, usa 100–250 cm.'
          : 'Selecciona una opción para continuar.');
      return;
    }
    await _saveDraft();
    if (_step == 0 && !_groupRegistered) {
      if (_selectedGroupSize > 1 && !_editingGroupMembers) {
        setState(() {
          _editingGroupMembers = true;
          while (_groupMembers.length < _selectedGroupSize - 1) {
            _groupMembers.add(_GroupMemberFields());
          }
        });
        return;
      }
      if (_editingGroupMembers) {
        final validMembers = _groupMembers.every((member) =>
            member.firstName.text.trim().isNotEmpty &&
            member.lastName.text.trim().isNotEmpty &&
            member.email.text.contains('@') &&
            member.birthDate != null &&
            isStrongPassword(member.password.text));
        if (!validMembers) {
          setState(() => _error =
              'Cada integrante necesita sus datos y una contraseña con mayúscula, minúscula, número y carácter especial (8 caracteres mínimo).');
          return;
        }
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await authController.registerClientGroupMembers(
            planId: _planId!,
            members: _groupMembers
                .map((member) => <String, String>{
                      'first_name': member.firstName.text.trim(),
                      'last_name': member.lastName.text.trim(),
                      'email': member.email.text.trim(),
                      'phone': member.phone.text.trim(),
                      'birth_date':
                          member.birthDate!.toIso8601String().substring(0, 10),
                      'password': member.password.text,
                    })
                .toList(),
          );
          if (!mounted) return;
          setState(() {
            _groupRegistered = true;
            _editingGroupMembers = false;
            _step = 1;
          });
        } on AuthException catch (e) {
          if (mounted) setState(() => _error = e.message);
        } catch (_) {
          if (mounted)
            setState(() =>
                _error = 'No se pudo registrar el grupo. Intenta de nuevo.');
        } finally {
          if (mounted) setState(() => _saving = false);
        }
        return;
      }
    }
    if (_step < 3) {
      setState(() {
        _step++;
        _error = null;
      });
      await _saveDraft();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await authController.saveClientOnboarding(
        planId: _planId!,
        trainerId: _trainerId,
        goal: _goal!,
        experienceLevel: _level!,
        daysPerWeek: _days!,
        weightKg: weightKg!,
        heightCm: heightCm,
        limitations:
            _limitations.text.trim().isEmpty ? null : _limitations.text.trim(),
      );
      final key = _draftKey;
      if (key != null) await _draftStorage.delete(key: key);
      if (!mounted) return;
      context.go('/home');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted)
        setState(
            () => _error = 'No se pudo guardar tu perfil. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _option(String title,
          {String? subtitle,
          required bool selected,
          required VoidCallback onTap}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: MusklCard(
            selected: selected,
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: TextStyle(color: AppColors.textMuted))
                    ],
                  ])),
              Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? AppColors.accent : AppColors.textMuted),
            ]),
          ),
        ),
      );

  Widget _stepContent() => switch (_step) {
        0 => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_editingGroupMembers) ...[
              const Text('REGISTRO DE INTEGRANTES'),
              const SizedBox(height: 8),
              Text(
                  'Cada persona tendrá su propia cuenta, contraseña y perfil. Todos compartirán el número de socio ${authController.session?.memberNumber ?? ''}.'),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _editingGroupMembers = false;
                          for (final member in _groupMembers) {
                            member.dispose();
                          }
                          _groupMembers.clear();
                        }),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Cambiar membresía'),
              ),
              for (var i = 0; i < _groupMembers.length; i++)
                _groupMemberForm(i),
            ] else if (_groupRegistered) ...[
              const Text('MEMBRESÍA DEL GRUPO'),
              const SizedBox(height: 12),
              _option(
                  _plans
                      .firstWhere((p) => p['id'] == _planId)['name']
                      .toString(),
                  subtitle:
                      'Plan compartido. Cada integrante configura su perfil individual.',
                  selected: true,
                  onTap: () {}),
            ] else ...[
              const Text('¿Cuántas personas se inscribirán?'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [1, 2, 3, 4].map((size) {
                  final selected = _selectedGroupSize == size;
                  return ChoiceChip(
                    label: Text(size == 1 ? '1 persona' : '$size personas'),
                    selected: selected,
                    onSelected: _saving
                        ? null
                        : (_) {
                            setState(() {
                              _selectedGroupSize = size;
                              _planId = null;
                              _editingGroupMembers = false;
                              for (final member in _groupMembers) {
                                member.dispose();
                              }
                              _groupMembers.clear();
                              _error = null;
                            });
                            _saveDraft();
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Elige tu membresía'),
              const SizedBox(height: 14),
              if (_plansForSelectedGroupSize.isEmpty)
                Text(
                  'El gimnasio todavía no ofrece una membresía para esta cantidad de personas.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              for (final plan in _plansForSelectedGroupSize)
                _option(plan['name'].toString(),
                    subtitle:
                        '${plan['price_mxn'] == null ? 'Precio por confirmar' : '\$${plan['price_mxn']} MXN'} · ${plan['duration_days']} días · ${_selectedGroupSize == 1 ? 'Individual' : 'Para $_selectedGroupSize personas'}',
                    selected: _planId == plan['id'], onTap: () {
                  setState(() {
                    _planId = plan['id'].toString();
                    _editingGroupMembers = false;
                    _groupRegistered = false;
                    for (final member in _groupMembers) {
                      member.dispose();
                    }
                    _groupMembers.clear();
                  });
                  _saveDraft();
                }),
            ],
          ]),
        1 => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text(
                'Elige un entrenador ahora o continúa sin uno. Al finalizar tu perfil, le enviaremos la solicitud y podrá aceptarte o rechazarla.'),
            const SizedBox(height: 14),
            if (_trainers.isEmpty)
              const MusklCard(
                  child: Text(
                      'No hay entrenadores activos disponibles. Puedes finalizar tu perfil y solicitar uno después.')),
            for (final trainer in _trainers)
              _option('${trainer['first_name']} ${trainer['last_name']}',
                  subtitle: trainer['specialty']?.toString(),
                  selected: _trainerId == trainer['id'], onTap: () {
                setState(() => _trainerId = trainer['id'].toString());
                _saveDraft();
              }),
            _option('Elegir después',
                subtitle:
                    'Podrás enviar una solicitud desde el panel cuando quieras.',
                selected: _trainerId == null, onTap: () {
              setState(() => _trainerId = null);
              _saveDraft();
            }),
          ]),
        2 => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('¿Cuál es tu objetivo?'),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _goals.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final selected = _goal == goal;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: goal,
                  child: InkWell(
                    onTap: () {
                      setState(() => _goal = goal);
                      _saveDraft();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : AppColors.surfaceHigh,
                          width: selected ? 2 : 1,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: selected
                              ? [
                                  AppColors.red.withValues(alpha: .2),
                                  AppColors.surface,
                                ]
                              : [AppColors.surfaceRaised, AppColors.surface],
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _goalIcons[goal] ?? Icons.fitness_center,
                                  size: 46,
                                  color: selected
                                      ? AppColors.red
                                      : AppColors.accent,
                                ),
                                const SizedBox(height: 14),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    goal,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (selected)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Icon(Icons.check_circle,
                                    color: AppColors.accent),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ]),
        3 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Nivel de experiencia'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['principiante', 'intermedio', 'avanzado']
                  .map((v) => ChoiceChip(
                        label: Text(v.toUpperCase()),
                        selected: _level == v,
                        onSelected: (_) {
                          setState(() => _level = v);
                          _saveDraft();
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            const Text('Días disponibles por semana'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [3, 4, 5, 6]
                  .map((v) => ChoiceChip(
                        label: Text('$v días'),
                        selected: _days == v,
                        onSelected: (_) {
                          setState(() => _days = v);
                          _saveDraft();
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            if (_trainerId != null)
              Builder(builder: (context) {
                final selectedTrainer =
                    _trainers.cast<Map<String, dynamic>?>().firstWhere(
                          (trainer) => trainer?['id'].toString() == _trainerId,
                          orElse: () => null,
                        );
                return MusklCard(
                  child: Row(children: [
                    const Icon(Icons.fitness_center, color: AppColors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ENTRENADOR ELEGIDO',
                              style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800)),
                          Text(selectedTrainer == null
                              ? 'Solicitud de entrenador seleccionada'
                              : '${selectedTrainer['first_name']} ${selectedTrainer['last_name']}'),
                        ],
                      ),
                    ),
                  ]),
                );
              })
            else
              const MusklCard(
                  child: Text(
                      'No elegiste entrenador. Podrás solicitar uno desde tu panel cuando termines el registro.')),
            const SizedBox(height: 20),
            const Text('Datos físicos'),
            const SizedBox(height: 8),
            MusklTextField(
                label: 'Peso (kg)',
                hint: 'Ej. 68.5',
                controller: _weightKg,
                icon: Icons.monitor_weight_outlined,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) {
                  setState(() => _error = null);
                  _saveDraft();
                }),
            const SizedBox(height: 12),
            MusklTextField(
                label: 'Estatura en centímetros (opcional)',
                hint: 'Ej. 165',
                controller: _heightCm,
                icon: Icons.height,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) {
                  setState(() => _error = null);
                  _saveDraft();
                }),
            const SizedBox(height: 20),
            MusklTextField(
                label: 'Lesiones o limitaciones (opcional)',
                controller: _limitations,
                icon: Icons.health_and_safety_outlined),
          ]),
        _ => const SizedBox.shrink(),
      };

  Widget _groupMemberForm(int index) {
    final member = _groupMembers[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('INTEGRANTE ${index + 2}',
            style: TextStyle(
                color: AppColors.accent, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        MusklTextField(
            label: 'Nombre',
            controller: member.firstName,
            icon: Icons.person_outline),
        const SizedBox(height: 8),
        MusklTextField(
            label: 'Apellidos',
            controller: member.lastName,
            icon: Icons.person_outline),
        const SizedBox(height: 8),
        MusklTextField(
            label: 'Correo personal',
            controller: member.email,
            icon: Icons.email_outlined),
        const SizedBox(height: 8),
        MusklTextField(
            label: 'Teléfono (opcional)',
            controller: member.phone,
            icon: Icons.phone_outlined),
        const SizedBox(height: 8),
        _birthDateInput(context,
            value: member.birthDate,
            label: 'Fecha de nacimiento *',
            onTap: _saving
                ? () {}
                : () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: member.birthDate ??
                          DateTime(now.year - 18, now.month, now.day),
                      firstDate: DateTime(1900),
                      lastDate: now,
                      helpText: 'Fecha de nacimiento del integrante',
                      cancelText: 'Cancelar',
                      confirmText: 'Aceptar',
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        member.birthDate = picked;
                        _error = null;
                      });
                    }
                  }),
        const SizedBox(height: 8),
        MusklTextField(
            label: 'Contraseña individual segura',
            controller: member.password,
            icon: Icons.lock_outline,
            obscure: true,
            onChanged: (_) => setState(() {})),
        const SizedBox(height: 8),
        PasswordStrength(password: member.password.text),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => PrototypePage(
        title: 'Completa tu perfil',
        step: 'PASO ${_step + 1} DE 4',
        backWithinFlow: true,
        onBack: _saving ? null : _goBack,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                    'Configura tu membresía y preferencias para personalizar tu rutina.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Text(_error!,
                      style: const TextStyle(color: AppColors.danger)),
                  const SizedBox(height: 12),
                  if (_optionsFailed)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _retryOptions,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ),
                ],
                _stepContent(),
                const SizedBox(height: 20),
                MusklButton(
                    label: _saving
                        ? 'Guardando...'
                        : _step == 3
                            ? 'Finalizar'
                            : _step == 0 && _editingGroupMembers
                                ? 'Crear cuentas y continuar'
                                : _step == 0 &&
                                        _planId != null &&
                                        !_groupRegistered &&
                                        _selectedGroupSize > 1
                                    ? 'Agregar integrantes'
                                    : 'Continuar',
                    loading: _saving,
                    onPressed: _plans.isEmpty ? null : _continue),
              ]),
      );
}
