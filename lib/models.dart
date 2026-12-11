import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _fecha(dynamic v) =>
    v is Timestamp ? v.toDate() : DateTime.now();

List<String> _lista(dynamic v) =>
    v is List ? v.map((e) => e.toString()).toList() : <String>[];

class Ronda {
  final String id, nombre, codigo;
  final List<String> miembros;
  Ronda(this.id, this.nombre, this.codigo, this.miembros);
  factory Ronda.from(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Ronda(d.id, m['nombre'] ?? 'Ronda', m['codigo'] ?? '',
        _lista(m['miembros']));
  }
}

class Jugador {
  final String id, nombre;
  final String? uid;
  Jugador(this.id, this.nombre, this.uid);
  factory Jugador.from(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Jugador(d.id, m['nombre'] ?? '', m['uid'] as String?);
  }
}

class Equipo {
  final String id, nombre;
  final List<String> jugadores;
  final List<String> nombres;
  Equipo(this.id, this.nombre, this.jugadores, this.nombres);
  String get integrantes => nombres.join(' · ');
  factory Equipo.from(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Equipo(d.id, m['nombre'] ?? '', _lista(m['jugadores']),
        _lista(m['nombres']));
  }
}

class Partida {
  final String id;
  final String equipoA, equipoB, nombreA, nombreB, integrantesA, integrantesB;
  final List<String> jugadoresA, jugadoresB;
  final int puntosA, puntosB, objetivo;
  final bool flor;
  final String estado; // 'jugando' | 'terminada'
  final String? ganador; // 'A' | 'B'
  final String cargadaPor;
  final DateTime creada;

  Partida({
    required this.id,
    required this.equipoA,
    required this.equipoB,
    required this.nombreA,
    required this.nombreB,
    required this.integrantesA,
    required this.integrantesB,
    required this.jugadoresA,
    required this.jugadoresB,
    required this.puntosA,
    required this.puntosB,
    required this.objetivo,
    required this.flor,
    required this.estado,
    required this.ganador,
    required this.cargadaPor,
    required this.creada,
  });

  bool get terminada => estado == 'terminada';
  String? get equipoGanador =>
      ganador == 'A' ? equipoA : ganador == 'B' ? equipoB : null;
  String? get equipoPerdedor =>
      ganador == 'A' ? equipoB : ganador == 'B' ? equipoA : null;
  String get nombreGanador => ganador == 'A' ? nombreA : nombreB;

  factory Partida.from(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Partida(
      id: d.id,
      equipoA: m['equipoA'] ?? '',
      equipoB: m['equipoB'] ?? '',
      nombreA: m['nombreA'] ?? 'Equipo 1',
      nombreB: m['nombreB'] ?? 'Equipo 2',
      integrantesA: m['integrantesA'] ?? '',
      integrantesB: m['integrantesB'] ?? '',
      jugadoresA: _lista(m['jugadoresA']),
      jugadoresB: _lista(m['jugadoresB']),
      puntosA: (m['puntosA'] ?? 0) as int,
      puntosB: (m['puntosB'] ?? 0) as int,
      objetivo: (m['objetivo'] ?? 30) as int,
      flor: m['flor'] ?? true,
      estado: m['estado'] ?? 'jugando',
      ganador: m['ganador'] as String?,
      cargadaPor: m['cargadaPor'] ?? '',
      creada: _fecha(m['creada']),
    );
  }
}
