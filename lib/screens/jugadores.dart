import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../stats.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';

class JugadoresScreen extends StatefulWidget {
  const JugadoresScreen({super.key});
  @override
  State<JugadoresScreen> createState() => _JugadoresScreenState();
}

class _JugadoresScreenState extends State<JugadoresScreen> {
  final _nombre = TextEditingController();

  Future<void> _agregar() async {
    final n = _nombre.text.trim();
    if (n.isEmpty) return;
    _nombre.clear();
    await Db.agregarJugador(RondaScope.of(context).ronda.id, n);
  }

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final rec = recordJugadores(terminadas(s.partidas));
    const colores = [C.gold, C.celeste, Color(0xFFD9C29A), Color(0xFFE59A8E)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Titulo('Jugadores',
            sub: 'Ronda ${s.ronda.nombre} · ${s.jugadores.length} paisanos'),
        const SizedBox(height: 16),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Sumar jugador sin cuenta', style: muted13),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        const InputDecoration(hintText: 'Nombre o apodo'),
                    onSubmitted: (_) => _agregar(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _agregar, child: const Text('Agregar')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: Text.rich(TextSpan(style: muted13, children: [
                    const TextSpan(text: 'O invitalos con el código '),
                    TextSpan(
                        text: s.ronda.codigo,
                        style: const TextStyle(
                            color: C.gold,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6)),
                  ])),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(
                        text: 'Sumate a mi ronda de truco en Truco Saint Teresa '
                            'con el código ${s.ronda.codigo}'));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Invitación copiada. Pegala en el grupo.')));
                  },
                  child: const Text('Copiar'),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            SizedBox(width: 52),
            Expanded(child: Text('JUGADOR', style: muted12)),
            SizedBox(width: 32, child: Text('PJ', textAlign: TextAlign.right, style: muted12)),
            SizedBox(width: 40, child: Text('PG', textAlign: TextAlign.right, style: muted12)),
            SizedBox(width: 56, child: Text('% GAN.', textAlign: TextAlign.right, style: muted12)),
          ]),
        ),
        const SizedBox(height: 8),
        for (final (i, j) in s.jugadores.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tarjeta(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colores[i % colores.length],
                  child: Text(
                      j.nombre.length >= 2
                          ? j.nombre.substring(0, 2).toUpperCase()
                          : j.nombre.toUpperCase(),
                      style: const TextStyle(
                          color: C.bg, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(j.nombre,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(j.uid != null ? 'con cuenta' : 'sin cuenta',
                          style: muted12),
                    ],
                  ),
                ),
                SizedBox(
                    width: 32,
                    child: Text('${rec[j.id]?.jugadas ?? 0}',
                        textAlign: TextAlign.right)),
                SizedBox(
                    width: 40,
                    child: Text('${rec[j.id]?.ganadas ?? 0}',
                        textAlign: TextAlign.right)),
                SizedBox(
                    width: 56,
                    child: Text(rec[j.id]?.pctTexto ?? '–',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            color: C.gold, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
      ],
    );
  }
}
