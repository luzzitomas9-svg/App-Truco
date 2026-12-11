import 'models.dart';

class Record {
  int ganadas = 0, perdidas = 0, mejorRacha = 0, rachaActual = 0;
  int get jugadas => ganadas + perdidas;
  double get pct => jugadas == 0 ? 0 : ganadas / jugadas;
  String get pctTexto => jugadas == 0 ? '–' : '${(pct * 100).round()}%';
  String get texto => '${ganadas}G ${perdidas}P';
}

/// Partidas terminadas, de la más vieja a la más nueva, filtradas por objetivo.
List<Partida> terminadas(List<Partida> todas, {int? objetivo}) => todas
    .where((p) => p.terminada && (objetivo == null || p.objetivo == objetivo))
    .toList()
  ..sort((a, b) => a.creada.compareTo(b.creada));

Map<String, Record> recordEquipos(List<Partida> ordenadas) {
  final r = <String, Record>{};
  for (final p in ordenadas) {
    final g = r.putIfAbsent(p.equipoGanador!, Record.new);
    final l = r.putIfAbsent(p.equipoPerdedor!, Record.new);
    g.ganadas++;
    g.rachaActual = g.rachaActual >= 0 ? g.rachaActual + 1 : 1;
    if (g.rachaActual > g.mejorRacha) g.mejorRacha = g.rachaActual;
    l.perdidas++;
    l.rachaActual = l.rachaActual <= 0 ? l.rachaActual - 1 : -1;
  }
  return r;
}

Map<String, Record> recordJugadores(List<Partida> ordenadas) {
  final r = <String, Record>{};
  for (final p in ordenadas) {
    final ganadores = p.ganador == 'A' ? p.jugadoresA : p.jugadoresB;
    final perdedores = p.ganador == 'A' ? p.jugadoresB : p.jugadoresA;
    for (final j in ganadores) {
      r.putIfAbsent(j, Record.new).ganadas++;
    }
    for (final j in perdedores) {
      r.putIfAbsent(j, Record.new).perdidas++;
    }
  }
  return r;
}

String rachaTexto(Record r) {
  if (r.jugadas == 0) return 'sin partidas';
  if (r.rachaActual >= 2) return '${r.rachaActual} ganadas seguidas';
  if (r.rachaActual == 1) return 'ganó la última';
  if (r.rachaActual <= -2) return '${-r.rachaActual} perdidas seguidas';
  return 'perdió la última';
}
