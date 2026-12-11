import 'package:flutter_test/flutter_test.dart';
import 'package:truco/models.dart';
import 'package:truco/services/update.dart';
import 'package:truco/stats.dart';

Partida _p(String a, String b, int pa, int pb, String? g, int dia) => Partida(
      id: '$dia',
      equipoA: a,
      equipoB: b,
      nombreA: a,
      nombreB: b,
      integrantesA: '',
      integrantesB: '',
      jugadoresA: ['j$a'],
      jugadoresB: ['j$b'],
      puntosA: pa,
      puntosB: pb,
      objetivo: 30,
      flor: true,
      estado: g == null ? 'jugando' : 'terminada',
      ganador: g,
      cargadaPor: 'Tomás',
      creada: DateTime(2026, 12, dia),
    );

void main() {
  test('compara versiones', () {
    expect(esMasNueva('v1.0.1', '1.0.0'), isTrue);
    expect(esMasNueva('v1.0.0', '1.0.0'), isFalse);
    expect(esMasNueva('v1.2.0', '1.10.0'), isFalse);
    expect(esMasNueva('v2.0.0+5', '1.9.9'), isTrue);
  });

  test('records y rachas de equipos', () {
    final ps = terminadas([
      _p('X', 'Y', 30, 20, 'A', 1),
      _p('X', 'Y', 30, 25, 'A', 2),
      _p('X', 'Y', 10, 30, 'B', 3),
      _p('X', 'Y', 12, 5, null, 4), // en juego, no cuenta
    ]);
    expect(ps.length, 3);
    final r = recordEquipos(ps);
    expect(r['X']!.texto, '2G 1P');
    expect(r['X']!.mejorRacha, 2);
    expect(rachaTexto(r['X']!), 'perdió la última');
    expect(rachaTexto(r['Y']!), 'ganó la última');
    final j = recordJugadores(ps);
    expect(j['jX']!.pctTexto, '67%');
  });
}
