import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';

class AnotadorScreen extends StatelessWidget {
  const AnotadorScreen({super.key, this.partidaId});
  final String? partidaId;

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    // La elegida, o la última que esté en juego.
    final id = partidaId ??
        s.partidas.where((p) => !p.terminada).map((p) => p.id).firstOrNull;
    if (id == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('No hay ninguna partida en juego',
                textAlign: TextAlign.center, style: slab(20)),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () => s.irA(0),
                child: const Text('Empezar una partida')),
          ]),
        ),
      );
    }
    return StreamBuilder<Partida>(
      stream: Db.partida(s.ronda.id, id),
      builder: (context, snap) {
        final p = snap.data;
        if (p == null) {
          return const Center(child: CircularProgressIndicator(color: C.gold));
        }
        return Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Partida a ${p.objetivo}', style: rye(22)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                                color: C.live, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text(
                            'En vivo para la ronda${p.flor ? ' · con flor' : ' · sin flor'}',
                            style: muted12),
                      ]),
                    ],
                  ),
                ),
                if (!p.terminada)
                  TextButton(
                    onPressed: () => _abandonar(context, p),
                    child: const Text('Abandonar',
                        style: TextStyle(color: C.muted)),
                  ),
              ]),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _Equipo(p: p, lado: 'A')),
                    const SizedBox(width: 10),
                    Expanded(child: _Equipo(p: p, lado: 'B')),
                  ],
                ),
              ),
            ],
          ),
          if (p.terminada) _Final(p: p),
        ]);
      },
    );
  }

  Future<void> _abandonar(BuildContext context, Partida p) async {
    final s = RondaScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('¿Abandonar la partida?', style: slab(20)),
        content: const Text('Se borra y no cuenta para las estadísticas.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Seguir jugando')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Abandonar')),
        ],
      ),
    );
    if (ok == true) {
      await Db.abandonarPartida(s.ronda.id, p.id);
      s.irA(0);
    }
  }
}

class _Equipo extends StatelessWidget {
  const _Equipo({required this.p, required this.lado});
  final Partida p;
  final String lado;

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final esA = lado == 'A';
    final color = esA ? C.gold : C.celeste;
    final puntos = esA ? p.puntosA : p.puntosB;
    final nombre = esA ? p.nombreA : p.nombreB;
    final integrantes = esA ? p.integrantesA : p.integrantesB;
    final estado = puntos >= p.objetivo
        ? 'ganó'
        : p.objetivo == 30
            ? (puntos < 15 ? 'en las malas' : 'en las buenas')
            : 'faltan ${p.objetivo - puntos}';

    void sumar(int n) => Db.sumar(s.ronda.id, p.id, lado, n);

    Widget boton(String t, int n, {bool principal = false}) => SizedBox(
          height: 52,
          child: principal
              ? FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: C.bg,
                      minimumSize: const Size(0, 52),
                      padding: EdgeInsets.zero,
                      textStyle: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                  onPressed: () => sumar(n),
                  child: Text(t))
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: EdgeInsets.zero,
                      backgroundColor: n > 0 ? C.surface2 : null),
                  onPressed: () => sumar(n),
                  child: Text(t)),
        );

    final grupos = p.objetivo ~/ 5;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
          color: C.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Text(nombre,
            textAlign: TextAlign.center,
            style: slab(18, color: color)),
        if (integrantes.isNotEmpty)
          Text(integrantes, textAlign: TextAlign.center, style: muted12),
        Text('$puntos', style: slab(46)),
        Text(estado, style: muted12),
        const SizedBox(height: 10),
        Expanded(
          child: p.objetivo <= 30
              ? Column(children: [
                  for (var i = 0; i < grupos; i++) ...[
                    if (p.objetivo == 30 && (i == 0 || i == 3))
                      _Separador(i == 0 ? 'Malas' : 'Buenas'),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Fosforos((puntos - i * 5).clamp(0, 5)),
                    ),
                  ],
                ])
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: puntos / p.objetivo,
                        minHeight: 12,
                        color: color,
                        backgroundColor: C.bg,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: boton('+1', 1, principal: true)),
          const SizedBox(width: 6),
          Expanded(child: boton('+2', 2)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: boton('+3', 3)),
          const SizedBox(width: 6),
          Expanded(child: boton('−1', -1)),
        ]),
      ]),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador(this.texto);
  final String texto;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          const Expanded(child: Divider(color: C.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(texto.toUpperCase(),
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w600,
                    color: C.muted)),
          ),
          const Expanded(child: Divider(color: C.border)),
        ]),
      );
}

class _Final extends StatelessWidget {
  const _Final({required this.p});
  final Partida p;
  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final color = p.ganador == 'A' ? C.gold : C.celeste;
    return Positioned.fill(
      child: Container(
        color: const Color(0xDB0B0603),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Tarjeta(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('FIN DE LA PARTIDA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                      color: C.muted)),
              const SizedBox(height: 8),
              Text('Ganó ${p.nombreGanador}',
                  textAlign: TextAlign.center, style: slab(30, color: color)),
              const SizedBox(height: 6),
              Text('${p.puntosA} a ${p.puntosB} · partida a ${p.objetivo}',
                  textAlign: TextAlign.center, style: muted13),
              const SizedBox(height: 4),
              const Text('Ya quedó guardada para toda la ronda.',
                  textAlign: TextAlign.center, style: muted12),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final id = await Db.revancha(s.ronda.id, p);
                  s.abrirPartida(id);
                },
                child: const Text('Revancha'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: () => s.irA(4),
                  child: const Text('Ver estadísticas')),
              TextButton(
                onPressed: () => Db.sumar(
                    s.ronda.id, p.id, p.ganador!, -1),
                child: const Text('Me equivoqué, restar un punto',
                    style: TextStyle(color: C.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
