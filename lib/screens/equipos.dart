import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../stats.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';

class EquiposScreen extends StatefulWidget {
  const EquiposScreen({super.key});
  @override
  State<EquiposScreen> createState() => _EquiposScreenState();
}

class _EquiposScreenState extends State<EquiposScreen> {
  final _nombre = TextEditingController();
  int _tam = 2;
  final List<String> _elegidos = [];

  Future<void> _crear() async {
    final s = RondaScope.of(context);
    if (_elegidos.length != _tam) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Elegí $_tam jugador${_tam == 1 ? '' : 'es'}.')));
      return;
    }
    final integrantes =
        s.jugadores.where((j) => _elegidos.contains(j.id)).toList();
    final nombre = _nombre.text.trim().isEmpty
        ? integrantes.map((j) => j.nombre).join(' y ')
        : _nombre.text.trim();
    await Db.crearEquipo(s.ronda.id, nombre, integrantes);
    setState(() {
      _nombre.clear();
      _elegidos.clear();
    });
  }

  Future<void> _borrar(String id, String nombre) async {
    final s = RondaScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('¿Borrar $nombre?', style: slab(20)),
        content: const Text(
            'Las partidas que ya jugó siguen contando en el historial.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Borrar')),
        ],
      ),
    );
    if (ok == true) await Db.borrarEquipo(s.ronda.id, id);
  }

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final rec = recordEquipos(terminadas(s.partidas));
    _elegidos.removeWhere((id) => !s.jugadores.any((j) => j.id == id));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        const Titulo('Equipos'),
        const SizedBox(height: 16),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Armar equipo', style: slab(18)),
              const SizedBox(height: 12),
              TextField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Nombre del equipo (opcional)'),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Expanded(
                    child: Text('Jugadores por equipo', style: muted13)),
                SizedBox(
                  width: 156,
                  child: Pastillas<int>(
                    opciones: const [(1, '1'), (2, '2'), (3, '3')],
                    valor: _tam,
                    alto: 36,
                    onCambio: (v) => setState(() {
                      _tam = v;
                      while (_elegidos.length > v) {
                        _elegidos.removeLast();
                      }
                    }),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Text('Elegí $_tam · elegidos ${_elegidos.length}',
                  style: muted13),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final j in s.jugadores)
                  FilterChip(
                    label: Text(j.nombre),
                    selected: _elegidos.contains(j.id),
                    showCheckmark: false,
                    selectedColor: C.celeste,
                    labelStyle: TextStyle(
                        color: _elegidos.contains(j.id) ? C.bg : C.text,
                        fontWeight: FontWeight.w500),
                    backgroundColor: C.surface,
                    side: BorderSide(
                        color: _elegidos.contains(j.id) ? C.celeste : C.border),
                    onSelected: (on) => setState(() {
                      if (on && _elegidos.length < _tam) _elegidos.add(j.id);
                      if (!on) _elegidos.remove(j.id);
                    }),
                  ),
              ]),
              const SizedBox(height: 14),
              FilledButton(onPressed: _crear, child: const Text('Crear equipo')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Equipos de la ronda', style: muted13),
        const SizedBox(height: 8),
        if (s.equipos.isEmpty)
          const Tarjeta(child: Text('Todavía no hay equipos.')),
        for (final e in s.equipos)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tarjeta(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.nombre,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(e.integrantes, style: muted12),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rec[e.id]?.texto ?? '0G 0P',
                        style: const TextStyle(
                            color: C.gold, fontWeight: FontWeight.w600)),
                    Text(rachaTexto(rec[e.id] ?? Record()), style: muted12),
                  ],
                ),
                IconButton(
                  tooltip: 'Borrar equipo',
                  icon: const Icon(Icons.delete_outline, color: C.muted),
                  onPressed: () => _borrar(e.id, e.nombre),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}
