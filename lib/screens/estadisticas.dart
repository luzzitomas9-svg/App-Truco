import 'package:material_ui/material_ui.dart';

import '../stats.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});
  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  int _filtro = 0; // 0 = todas

  @override
  Widget build(BuildContext context) {
    final s = RondaScope.of(context);
    final lista = terminadas(s.partidas, objetivo: _filtro == 0 ? null : _filtro);
    final recE = recordEquipos(lista);
    final recJ = recordJugadores(lista);

    // Nombre de cada equipo, también de los ya borrados (sale de las partidas).
    final nombres = <String, String>{};
    for (final p in lista) {
      nombres[p.equipoA] = p.nombreA;
      nombres[p.equipoB] = p.nombreB;
    }
    for (final e in s.equipos) {
      nombres[e.id] = e.nombre;
    }
    final ranking = recE.entries.toList()
      ..sort((a, b) {
        final c = b.value.pct.compareTo(a.value.pct);
        return c != 0 ? c : b.value.ganadas.compareTo(a.value.ganadas);
      });
    final mejorRacha = recE.entries.isEmpty
        ? null
        : recE.entries.reduce(
            (a, b) => b.value.mejorRacha > a.value.mejorRacha ? b : a);
    final dif = lista.isEmpty
        ? 0.0
        : lista
                .map((p) => (p.puntosA - p.puntosB).abs())
                .reduce((a, b) => a + b) /
            lista.length;
    final jugadores = {for (final j in s.jugadores) j.id: j.nombre};
    final rankingJ = recJ.entries
        .where((e) => jugadores.containsKey(e.key))
        .toList()
      ..sort((a, b) => b.value.pct.compareTo(a.value.pct));

    Widget dato(String valor, String label) => Expanded(
          child: Tarjeta(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(valor, style: slab(26)),
                const SizedBox(height: 4),
                Text(label, style: muted12),
              ],
            ),
          ),
        );

    Widget barra(int pos, String nombre, Record r) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Text('$pos. $nombre',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14))),
              Text('${r.texto} · ', style: muted13),
              Text(r.pctTexto,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: r.pct,
                  minHeight: 8,
                  color: C.gold,
                  backgroundColor: C.bg),
            ),
          ]),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Titulo('Estadísticas',
            sub: 'De toda la ronda ${s.ronda.nombre}, cargadas por cualquiera'),
        const SizedBox(height: 14),
        Pastillas<int>(
          opciones: const [(0, 'Todas'), (15, 'A 15'), (30, 'A 30'), (100, 'A 100')],
          valor: _filtro,
          alto: 40,
          onCambio: (v) => setState(() => _filtro = v),
        ),
        const SizedBox(height: 14),
        Row(children: [
          dato('${lista.length}', 'partidas jugadas'),
          const SizedBox(width: 8),
          dato('${mejorRacha?.value.mejorRacha ?? 0}',
              mejorRacha == null
                  ? 'mejor racha'
                  : 'mejor racha (${nombres[mejorRacha.key] ?? '?'})'),
          const SizedBox(width: 8),
          dato(dif.toStringAsFixed(1), 'diferencia media'),
        ]),
        const SizedBox(height: 14),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ranking de equipos', style: slab(18)),
              const SizedBox(height: 10),
              if (ranking.isEmpty)
                const Text('Todavía no hay partidas terminadas.',
                    style: muted13),
              for (final (i, e) in ranking.indexed)
                barra(i + 1, nombres[e.key] ?? '?', e.value),
            ],
          ),
        ),
        if (rankingJ.isNotEmpty) ...[
          const SizedBox(height: 14),
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ranking de jugadores', style: slab(18)),
                const SizedBox(height: 10),
                for (final (i, e) in rankingJ.indexed)
                  barra(i + 1, jugadores[e.key]!, e.value),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        const Text('Historial', style: muted13),
        const SizedBox(height: 8),
        for (final p in lista.reversed.take(50))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tarjeta(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Expanded(
                    child: Text(
                        '${p.nombreA} ${p.puntosA} – ${p.puntosB} ${p.nombreB}')),
                const SizedBox(width: 8),
                Text('a ${p.objetivo} · ${fechaCorta(p.creada)} · ${p.cargadaPor}',
                    style: muted12),
              ]),
            ),
          ),
      ],
    );
  }
}
