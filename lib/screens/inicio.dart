import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';
import 'apodo.dart';

void mostrarRonda(BuildContext context, Ronda r) {
  showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(r.nombre, style: slab(22)),
            const SizedBox(height: 4),
            Text('${r.miembros.length} paisanos en la ronda', style: muted13),
            const SizedBox(height: 16),
            const Text('Código para invitar', style: muted13),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                  child: Text(r.codigo,
                      style: slab(26, color: C.gold))),
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: r.codigo));
                  Navigator.pop(c);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Código copiado. Pasáselo a tus amigos.')));
                },
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copiar'),
              ),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(c);
                cambiarApodo(context);
              },
              icon: const Icon(Icons.edit, size: 18),
              label: Text('Cambiar mi nombre (${Db.miNombre})'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.pop(c);
                Db.elegirRonda(null);
              },
              child: const Text('Cambiar de ronda'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                FirebaseAuth.instance.signOut();
              },
              child: const Text('Cerrar sesión', style: TextStyle(color: C.muted)),
            ),
          ],
        ),
      ),
    ),
  );
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  String? _a, _b;
  int _objetivo = 30;
  bool _flor = true, _creando = false;

  Future<void> _empezar(List<Equipo> equipos) async {
    final s = RondaScope.of(context);
    final a = equipos.where((e) => e.id == _a).firstOrNull;
    final b = equipos.where((e) => e.id == _b).firstOrNull;
    if (a == null || b == null || a.id == b.id) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Elegí dos equipos distintos.')));
      return;
    }
    setState(() => _creando = true);
    try {
      final id = await Db.crearPartida(s.ronda.id,
          a: a, b: b, objetivo: _objetivo, flor: _flor);
      s.abrirPartida(id);
    } finally {
      if (mounted) setState(() => _creando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final equipos = s.equipos;
    if (_a != null && !equipos.any((e) => e.id == _a)) _a = null;
    if (_b != null && !equipos.any((e) => e.id == _b)) _b = null;
    _a ??= equipos.isNotEmpty ? equipos[0].id : null;
    _b ??= equipos.length > 1 ? equipos[1].id : null;
    final enJuego = s.partidas.where((p) => !p.terminada).toList();
    final ultimas = s.partidas.where((p) => p.terminada).take(5).toList();

    DropdownButtonFormField<String> selector(
            String label, String? valor, ValueChanged<String?> cambio) =>
        DropdownButtonFormField<String>(
          initialValue: valor,
          isExpanded: true,
          dropdownColor: C.surface,
          decoration: InputDecoration(labelText: label, fillColor: C.surface),
          items: [
            for (final e in equipos)
              DropdownMenuItem(
                  value: e.id,
                  child: Text('${e.nombre} · ${e.integrantes}',
                      overflow: TextOverflow.ellipsis)),
          ],
          onChanged: cambio,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ActionChip(
            avatar: const Icon(Icons.groups, size: 18, color: C.gold),
            label: Text(
                'Ronda ${s.ronda.nombre} · ${s.ronda.miembros.length} paisanos'),
            backgroundColor: C.surface,
            side: BorderSide.none,
            onPressed: () => mostrarRonda(context, s.ronda),
          ),
        ),
        const SizedBox(height: 8),
        const Titulo('Nueva partida'),
        const SizedBox(height: 16),
        if (equipos.length < 2)
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Para empezar hacen falta al menos dos equipos.'),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () => s.irA(3),
                    child: const Text('Armar equipos')),
              ],
            ),
          )
        else ...[
          selector('Equipo 1', _a, (v) => setState(() => _a = v)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Center(child: Text('contra', style: muted13)),
          ),
          selector('Equipo 2', _b, (v) => setState(() => _b = v)),
          const SizedBox(height: 16),
          const Text('¿A cuántos puntos?', style: muted13),
          const SizedBox(height: 8),
          Pastillas<int>(
            opciones: const [(15, '15'), (30, '30'), (100, '100')],
            valor: _objetivo,
            alto: 52,
            onCambio: (v) => setState(() => _objetivo = v),
          ),
          const SizedBox(height: 12),
          Material(
            color: C.surface,
            borderRadius: BorderRadius.circular(12),
            child: SwitchListTile(
              value: _flor,
              onChanged: (v) => setState(() => _flor = v),
              title: const Text('Se juega con flor'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _creando ? null : () => _empezar(equipos),
            child: Text('Empezar partida a $_objetivo'),
          ),
        ],
        if (enJuego.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Partidas en juego', style: muted13),
          const SizedBox(height: 8),
          for (final p in enJuego)
            _FilaPartida(
              p,
              trailing: const Text('En vivo',
                  style: TextStyle(color: C.live, fontSize: 12)),
              onTap: () => s.abrirPartida(p.id),
            ),
        ],
        if (ultimas.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('Últimas partidas', style: muted13),
          const SizedBox(height: 8),
          for (final p in ultimas)
            _FilaPartida(p,
                trailing: Text('a ${p.objetivo} · cargó ${p.cargadaPor}',
                    style: muted12)),
        ],
      ],
    );
  }
}

class _FilaPartida extends StatelessWidget {
  const _FilaPartida(this.p, {required this.trailing, this.onTap});
  final Partida p;
  final Widget trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final ganoA = p.ganador == 'A', ganoB = p.ganador == 'B';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: p.nombreA,
                      style: TextStyle(
                          fontWeight: ganoA ? FontWeight.w700 : null,
                          color: ganoA ? C.gold : null)),
                  TextSpan(text: '  ${p.puntosA} – ${p.puntosB}  '),
                  TextSpan(
                      text: p.nombreB,
                      style: TextStyle(
                          fontWeight: ganoB ? FontWeight.w700 : null,
                          color: ganoB ? C.gold : null)),
                ])),
              ),
              const SizedBox(width: 8),
              trailing,
            ]),
          ),
        ),
      ),
    );
  }
}
