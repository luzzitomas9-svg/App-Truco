import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

/// Repositorio donde GitHub publica cada APK nueva (Releases).
const _repo = 'luzzitomas9-svg/App-Truco';

bool esMasNueva(String remota, String local) {
  List<int> partes(String v) => v
      .replaceFirst(RegExp(r'^v'), '')
      .split('+')
      .first
      .split('.')
      .map((e) => int.tryParse(e) ?? 0)
      .toList();
  final a = partes(remota), b = partes(local);
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

Future<void> buscarActualizacion(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
      const SnackBar(content: Text('Buscando actualización…')));
  try {
    final info = await PackageInfo.fromPlatform();
    final r = await http.get(
      Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
      headers: {'Accept': 'application/vnd.github+json'},
    ).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final tag = (j['tag_name'] ?? '') as String;
    final assets = (j['assets'] as List? ?? []).cast<Map<String, dynamic>>();
    final apk = assets
        .where((a) => (a['name'] as String? ?? '').endsWith('.apk'))
        .map((a) => a['browser_download_url'] as String)
        .firstOrNull;
    messenger.hideCurrentSnackBar();
    if (!esMasNueva(tag, info.version) || apk == null) {
      messenger.showSnackBar(const SnackBar(
          content: Text('¡Listo! Ya tenés la última versión')));
      return;
    }
    if (!context.mounted) return;
    final bajar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hay una versión nueva', style: slab(20)),
        content: Text(
            'Tenés la ${info.version} y salió la ${tag.replaceFirst('v', '')}. '
            'Se va a descargar la APK: cuando termine, abrila e instalala encima.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Más tarde')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Actualizar')),
        ],
      ),
    );
    if (bajar == true) {
      await launchUrl(Uri.parse(apk), mode: LaunchMode.externalApplication);
    }
  } catch (_) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(
        content: Text('No pude buscar actualizaciones. ¿Tenés internet?')));
  }
}
