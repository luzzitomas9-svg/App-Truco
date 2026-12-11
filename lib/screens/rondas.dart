import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

class RondasScreen extends StatefulWidget {
  const RondasScreen({super.key});
  @override
  State<RondasScreen> createState() => _RondasScreenState();
}

class _RondasScreenState extends State<RondasScreen> {
  final _codigo = TextEditingController();
  bool _cargando = false;

  void _aviso(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _unirme() async {
    if (_codigo.text.trim().isEmpty) return;
    setState(() => _cargando = true);
    try {
      final ok = await Db.unirmeConCodigo(_codigo.text);
      if (!ok) _aviso('No hay ninguna ronda con ese código.');
    } catch (_) {
      _aviso('No me pude unir. Probá de nuevo.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _crear() async {
    final ctrl = TextEditingController();
    final nombre = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Nueva ronda', style: slab(20)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(labelText: 'Nombre (ej.: La Pulpería)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, ctrl.text.trim()),
              child: const Text('Crear')),
        ],
      ),
    );
    if (nombre == null || nombre.isEmpty) return;
    setState(() => _cargando = true);
    try {
      await Db.crearRonda(nombre);
    } catch (_) {
      _aviso('No se pudo crear la ronda.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barraApp(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('¡Buenas, ${Db.miNombre}!', style: slab(22)),
          const SizedBox(height: 16),
          const Text('Tus rondas', style: muted13),
          const SizedBox(height: 8),
          StreamBuilder<List<Ronda>>(
            stream: Db.misRondas(),
            builder: (context, snap) {
              final rondas = snap.data ?? [];
              if (rondas.isEmpty) {
                return const Tarjeta(
                    child: Text('Todavía no estás en ninguna ronda. '
                        'Creá una o unite con el código que te pasaron.'));
              }
              return Column(children: [
                for (final r in rondas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: C.surface,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        title: Text(r.nombre,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${r.miembros.length} paisanos',
                            style: muted12),
                        trailing: const Text('Entrar →',
                            style: TextStyle(color: C.gold)),
                        onTap: () => Db.elegirRonda(r.id),
                      ),
                    ),
                  ),
              ]);
            },
          ),
          const SizedBox(height: 12),
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('¿Te pasaron un código? Unite a su ronda',
                    style: muted13),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _codigo,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(hintText: 'PAMPA-27'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                      onPressed: _cargando ? null : _unirme,
                      child: const Text('Unirme')),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _cargando ? null : _crear,
            icon: const Icon(Icons.add),
            label: const Text('Crear una ronda nueva'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            child: const Text('Cerrar sesión', style: TextStyle(color: C.muted)),
          ),
        ],
      ),
    );
  }
}
