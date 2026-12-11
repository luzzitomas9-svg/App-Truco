import 'package:material_ui/material_ui.dart';

import '../models.dart';

/// Datos de la ronda actual, compartidos por todas las pestañas.
class RondaScope extends InheritedWidget {
  const RondaScope({
    super.key,
    required this.ronda,
    required this.jugadores,
    required this.equipos,
    required this.partidas,
    required this.abrirPartida,
    required this.irA,
    required super.child,
  });

  final Ronda ronda;
  final List<Jugador> jugadores;
  final List<Equipo> equipos;
  final List<Partida> partidas;
  final void Function(String partidaId) abrirPartida;
  final void Function(int tab) irA;

  static RondaScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RondaScope>()!;

  @override
  bool updateShouldNotify(RondaScope old) =>
      ronda != old.ronda ||
      jugadores != old.jugadores ||
      equipos != old.equipos ||
      partidas != old.partidas;
}
