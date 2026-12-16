import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/muskl_button.dart';
import '../core/widgets/muskl_card.dart';
import 'app_update_service.dart';

class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({super.key, required this.release});

  final AppUpdateRelease release;

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  final _service = AppUpdateService();
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  Future<void> _install() async {
    setState(() {
      _downloading = true;
      _error = null;
    });
    try {
      await _service.downloadAndInstall(
        widget.release,
        onProgress: (value) {
          if (mounted) setState(() => _progress = value);
        },
      );
    } catch (error) {
      if (mounted) {
        setState(
            () => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        icon: const Icon(Icons.system_update_alt, color: AppColors.red),
        title: const Text('Actualización disponible'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                'MUSKL ${widget.release.version} · compilación ${widget.release.buildNumber}'),
            if (widget.release.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 10),
              MusklCard(
                child: Text(
                  widget.release.releaseNotes,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            if (_downloading) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(value: _progress == 0 ? null : _progress),
              const SizedBox(height: 6),
              Text('Descargando actualización… ${(_progress * 100).round()}%'),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.red)),
            ],
            const SizedBox(height: 8),
            Text(
              'Android mostrará su confirmación de instalación al terminar la descarga.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _downloading ? null : () => Navigator.pop(context),
            child: const Text('Después'),
          ),
          SizedBox(
            width: 145,
            child: MusklButton(
              label: _downloading ? 'Descargando…' : 'Actualizar',
              icon: Icons.download,
              loading: _downloading,
              onPressed: _downloading ? null : _install,
            ),
          ),
        ],
      );
}
