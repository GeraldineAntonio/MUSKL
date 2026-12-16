import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class AppUpdateRelease {
  const AppUpdateRelease({
    required this.version,
    required this.buildNumber,
    required this.tag,
    required this.apkUrl,
    required this.releaseNotes,
  });

  final String version;
  final int buildNumber;
  final String tag;
  final String apkUrl;
  final String releaseNotes;
}

class AppUpdateService {
  static const _native = MethodChannel('mx.muskl.muskl/app_updates');
  static const _releaseApi =
      'https://api.github.com/repos/GeraldineAntonio/MUSKL/releases/latest';

  Future<AppUpdateRelease?> latestUpdate() async {
    if (!Platform.isAndroid) return null;
    final installed = await _native.invokeMapMethod<String, dynamic>(
      'getInstalledVersion',
    );
    final currentBuild =
        int.tryParse(installed?['buildNumber']?.toString() ?? '');
    if (currentBuild == null) return null;

    final release = await _getJson(Uri.parse(_releaseApi));
    final assets = (release['assets'] as List? ?? const [])
        .whereType<Map>()
        .map((asset) => Map<String, dynamic>.from(asset))
        .toList();
    final metadataAsset = assets.cast<Map<String, dynamic>?>().firstWhere(
          (asset) => asset?['name'] == 'muskl-update.json',
          orElse: () => null,
        );
    final apkAsset = assets.cast<Map<String, dynamic>?>().firstWhere(
          (asset) => asset?['name'] == 'app-release.apk',
          orElse: () => null,
        );
    if (metadataAsset == null || apkAsset == null) return null;

    final metadata = await _getJson(
      Uri.parse(metadataAsset['browser_download_url'].toString()),
    );
    final build = int.tryParse(metadata['build_number']?.toString() ?? '');
    final tag = release['tag_name']?.toString() ?? '';
    final apkUrl = apkAsset['browser_download_url']?.toString() ?? '';
    if (build == null ||
        build <= currentBuild ||
        metadata['tag']?.toString() != tag ||
        !apkUrl.startsWith(
            'https://github.com/GeraldineAntonio/MUSKL/releases/download/')) {
      return null;
    }
    return AppUpdateRelease(
      version: metadata['version']?.toString() ?? 'Nueva versión',
      buildNumber: build,
      tag: tag,
      apkUrl: apkUrl,
      releaseNotes: (release['body']?.toString() ?? '').trim(),
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(uri);
      request.headers
          .set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'MUSKL-Android-Updater');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('GitHub respondió ${response.statusCode}.',
            uri: uri);
      }
      final body = await response.transform(utf8.decoder).join();
      final value = jsonDecode(body);
      if (value is! Map) throw const FormatException('Respuesta inválida.');
      return Map<String, dynamic>.from(value);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> downloadAndInstall(
    AppUpdateRelease release, {
    required void Function(double progress) onProgress,
  }) async {
    final cacheDirectory =
        await _native.invokeMethod<String>('getCacheDirectory');
    if (cacheDirectory == null || cacheDirectory.isEmpty) {
      throw StateError('No se encontró el almacenamiento temporal de la app.');
    }
    final apk = File('$cacheDirectory/muskl-${release.buildNumber}.apk');
    if (!await apk.exists() || await apk.length() == 0) {
      await _download(release.apkUrl, apk, onProgress);
    } else {
      onProgress(1);
    }

    final canInstall =
        await _native.invokeMethod<bool>('canInstallPackages') ?? false;
    if (!canInstall) {
      await _native.invokeMethod<void>('requestInstallPermission');
      throw StateError(
          'Android abrió el permiso para instalar actualizaciones de MUSKL. Actívalo y vuelve a tocar “Actualizar”.');
    }
    await _native.invokeMethod<void>('installApk', {'path': apk.path});
  }

  Future<void> _download(
    String url,
    File destination,
    void Function(double progress) onProgress,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    final temporary = File('${destination.path}.part');
    final sink = temporary.openWrite();
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.userAgentHeader, 'MUSKL-Android-Updater');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
            'No se pudo descargar la APK (${response.statusCode}).');
      }
      final total = response.contentLength;
      var received = 0;
      await for (final bytes in response) {
        sink.add(bytes);
        received += bytes.length;
        if (total > 0) onProgress(received / total);
      }
      await sink.flush();
      await sink.close();
      if (total > 0 && received != total) {
        throw const HttpException('La descarga de la APK quedó incompleta.');
      }
      await temporary.rename(destination.path);
      onProgress(1);
    } catch (_) {
      await sink.close();
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}
