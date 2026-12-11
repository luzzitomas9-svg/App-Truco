import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

String _sugerido() {
  final u = Db.yo;
  final n = u.displayName?.trim();
  if (n != null && n.isNotEmpty) return n.split(' ').first;
  return '';
}

/// Pantalla que aparece la primera vez: cada uno elige su nombre en la app.
class ApodoScreen extends StatefulWidget {
  const ApodoScreen({super.key});
  @override
  State<ApodoScreen> createState() => _ApodoScreenState();
}

class _ApodoScreenState extends State<ApodoScreen> {
  late final _ctrl = TextEditingController(text: _sugerido());
  bool _guardando = false;

  Future<void> _guardar() async {
    final n = _ctrl.text.trim();
    if (n.isEmpty) return;
    setState(() => _guardando = true);
    try {
      await Db.guardarApodo(n);
    } catch (_) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo guardar. Probá de nuevo.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: barraApp(),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Text('¿Cómo te dicen?', style: rye(26)),
            const SizedBox(height: 8),
            const Text(
                'Elegí el nombre o apodo con el que te van a ver tus amigos '
                'en las partidas y las estadísticas. Lo podés cambiar después.',
                style: TextStyle(fontSize: 15, color: C.muted)),
            const SizedBox(height: 20),
            TextField(
              controller: _ctrl,
              autofocus: true,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Tu nombre en la app'),
              onSubmitted: (_) => _guardar(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: const Text('Listo'),
            ),
          ],
        ),
      );
}

Future<void> cambiarApodo(BuildContext context) async {
  final ctrl = TextEditingController(text: Db.miNombre);
  final nuevo = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('Tu nombre en la app', style: slab(20)),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLength: 20,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nombre o apodo'),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c), child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(c, ctrl.text.trim()),
            child: const Text('Guardar')),
      ],
    ),
  );
  if (nuevo == null || nuevo.isEmpty) return;
  await Db.guardarApodo(nuevo);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Listo, ahora sos $nuevo en todas tus rondas.')));
  }
}
