import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/ronda_scope.dart';
import 'anotador.dart';
import 'equipos.dart';
import 'estadisticas.dart';
import 'inicio.dart';
import 'jugadores.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, required this.rondaId});
  final String rondaId;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  String? _partida;
  Ronda? _ronda;
  List<Jugador> _jugadores = const [];
  List<Equipo> _equipos = const [];
  List<Partida> _partidas = const [];
  final _subs = <StreamSubscription>[];

  @override
  void initState() {
    super.initState();
    final r = widget.rondaId;
    _subs.addAll([
      Db.rondaStream(r).listen((v) => setState(() => _ronda = v)),
      Db.jugadores(r).listen((v) => setState(() => _jugadores = v)),
      Db.equipos(r).listen((v) => setState(() => _equipos = v)),
      Db.partidas(r).listen((v) => setState(() => _partidas = v)),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ronda = _ronda;
    if (ronda == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: C.gold)));
    }
    final pantallas = [
      const InicioScreen(),
      AnotadorScreen(partidaId: _partida),
      const JugadoresScreen(),
      const EquiposScreen(),
      const EstadisticasScreen(),
    ];
    return RondaScope(
      ronda: ronda,
      jugadores: _jugadores,
      equipos: _equipos,
      partidas: _partidas,
      abrirPartida: (id) => setState(() {
        _partida = id;
        _tab = 1;
      }),
      irA: (t) => setState(() => _tab = t),
      child: Scaffold(
        appBar: barraApp(),
        body: pantallas[_tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (t) => setState(() => _tab = t),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.local_fire_department_outlined), label: 'Anotador'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Jugadores'),
            NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Equipos'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Estadísticas'),
          ],
        ),
      ),
    );
  }
}
