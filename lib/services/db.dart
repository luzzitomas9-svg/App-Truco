import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models.dart';

/// Acceso a Firestore. Todos los datos de una ronda viven en
/// rondas/{id}/jugadores, rondas/{id}/equipos y rondas/{id}/partidas.
class Db {
  static final _fs = FirebaseFirestore.instance;

  static User get yo => FirebaseAuth.instance.currentUser!;

  /// Nombre que cada uno eligió para mostrarse en la app.
  static String? apodo;

  static String get miNombre {
    if (apodo != null && apodo!.trim().isNotEmpty) return apodo!.trim();
    final u = yo;
    final n = u.displayName?.trim();
    if (n != null && n.isNotEmpty) return n.split(' ').first;
    return (u.email ?? 'Paisano').split('@').first;
  }

  static DocumentReference<Map<String, dynamic>> usuario(String uid) =>
      _fs.collection('usuarios').doc(uid);
  static DocumentReference<Map<String, dynamic>> ronda(String id) =>
      _fs.collection('rondas').doc(id);
  static CollectionReference<Map<String, dynamic>> _sub(String r, String c) =>
      ronda(r).collection(c);

  static Stream<Map<String, dynamic>> perfil() =>
      usuario(yo.uid).snapshots().map((d) => d.data() ?? {});

  /// Guarda el apodo y lo actualiza en todas las rondas donde juego.
  static Future<void> guardarApodo(String nuevo) async {
    nuevo = nuevo.trim();
    apodo = nuevo;
    await usuario(yo.uid).set({'apodo': nuevo}, SetOptions(merge: true));
    final rondas = await _fs
        .collection('rondas')
        .where('miembros', arrayContains: yo.uid)
        .get();
    for (final r in rondas.docs) {
      final mios = await _sub(r.id, 'jugadores')
          .where('uid', isEqualTo: yo.uid)
          .get();
      for (final j in mios.docs) {
        await j.reference.update({'nombre': nuevo});
        final equipos = await _sub(r.id, 'equipos')
            .where('jugadores', arrayContains: j.id)
            .get();
        for (final e in equipos.docs) {
          final ids = List<String>.from(e.data()['jugadores'] ?? []);
          final nombres = List<String>.from(e.data()['nombres'] ?? []);
          final i = ids.indexOf(j.id);
          if (i >= 0 && i < nombres.length) {
            nombres[i] = nuevo;
            await e.reference.update({'nombres': nombres});
          }
        }
      }
    }
  }

  static Future<void> elegirRonda(String? id) =>
      usuario(yo.uid).set({'rondaActual': id, 'nombre': miNombre},
          SetOptions(merge: true));

  static Stream<List<Ronda>> misRondas() => _fs
      .collection('rondas')
      .where('miembros', arrayContains: yo.uid)
      .snapshots()
      .map((q) => q.docs.map(Ronda.from).toList());

  static String _codigo() {
    const palabras = [
      'PAMPA', 'MATE', 'FACON', 'POTRO', 'TRUCO', 'ENVIDO', 'FLOR',
      'BOLEADORA', 'POROTO', 'GAUCHO', 'TERESA', 'ASADO'
    ];
    final r = Random();
    return '${palabras[r.nextInt(palabras.length)]}-${10 + r.nextInt(90)}';
  }

  static Future<void> crearRonda(String nombre) async {
    final doc = _fs.collection('rondas').doc();
    await doc.set({
      'nombre': nombre,
      'codigo': _codigo(),
      'miembros': [yo.uid],
      'creadaPor': yo.uid,
      'creada': FieldValue.serverTimestamp(),
    });
    await _sumarmeComoJugador(doc.id);
    await elegirRonda(doc.id);
  }

  /// Devuelve false si no existe una ronda con ese código.
  static Future<bool> unirmeConCodigo(String codigo) async {
    final q = await _fs
        .collection('rondas')
        .where('codigo', isEqualTo: codigo.trim().toUpperCase())
        .limit(1)
        .get();
    if (q.docs.isEmpty) return false;
    final id = q.docs.first.id;
    await ronda(id).update({
      'miembros': FieldValue.arrayUnion([yo.uid])
    });
    await _sumarmeComoJugador(id);
    await elegirRonda(id);
    return true;
  }

  static Future<void> _sumarmeComoJugador(String rondaId) async {
    final ya = await _sub(rondaId, 'jugadores')
        .where('uid', isEqualTo: yo.uid)
        .limit(1)
        .get();
    if (ya.docs.isNotEmpty) return;
    await _sub(rondaId, 'jugadores').add({
      'nombre': miNombre,
      'uid': yo.uid,
      'creado': FieldValue.serverTimestamp(),
    });
  }

  static Stream<Ronda> rondaStream(String id) =>
      ronda(id).snapshots().map(Ronda.from);

  static Stream<List<Jugador>> jugadores(String r) => _sub(r, 'jugadores')
      .orderBy('nombre')
      .snapshots()
      .map((q) => q.docs.map(Jugador.from).toList());

  static Stream<List<Equipo>> equipos(String r) => _sub(r, 'equipos')
      .orderBy('nombre')
      .snapshots()
      .map((q) => q.docs.map(Equipo.from).toList());

  static Stream<List<Partida>> partidas(String r) => _sub(r, 'partidas')
      .orderBy('creada', descending: true)
      .limit(500)
      .snapshots()
      .map((q) => q.docs.map(Partida.from).toList());

  static Stream<Partida> partida(String r, String id) =>
      _sub(r, 'partidas').doc(id).snapshots().map(Partida.from);

  static Future<void> agregarJugador(String r, String nombre) =>
      _sub(r, 'jugadores').add({
        'nombre': nombre,
        'uid': null,
        'creado': FieldValue.serverTimestamp(),
      });

  static Future<void> crearEquipo(
          String r, String nombre, List<Jugador> integrantes) =>
      _sub(r, 'equipos').add({
        'nombre': nombre,
        'jugadores': integrantes.map((j) => j.id).toList(),
        'nombres': integrantes.map((j) => j.nombre).toList(),
        'creado': FieldValue.serverTimestamp(),
      });

  static Future<void> borrarEquipo(String r, String id) =>
      _sub(r, 'equipos').doc(id).delete();

  static Future<String> crearPartida(String r,
      {required Equipo a,
      required Equipo b,
      required int objetivo,
      required bool flor}) async {
    final doc = await _sub(r, 'partidas').add({
      'equipoA': a.id,
      'equipoB': b.id,
      'nombreA': a.nombre,
      'nombreB': b.nombre,
      'integrantesA': a.integrantes,
      'integrantesB': b.integrantes,
      'jugadoresA': a.jugadores,
      'jugadoresB': b.jugadores,
      'puntosA': 0,
      'puntosB': 0,
      'objetivo': objetivo,
      'flor': flor,
      'estado': 'jugando',
      'ganador': null,
      'cargadaPor': miNombre,
      'cargadaPorUid': yo.uid,
      'creada': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  static Future<String> revancha(String r, Partida p) async {
    final doc = await _sub(r, 'partidas').add({
      'equipoA': p.equipoA,
      'equipoB': p.equipoB,
      'nombreA': p.nombreA,
      'nombreB': p.nombreB,
      'integrantesA': p.integrantesA,
      'integrantesB': p.integrantesB,
      'jugadoresA': p.jugadoresA,
      'jugadoresB': p.jugadoresB,
      'puntosA': 0,
      'puntosB': 0,
      'objetivo': p.objetivo,
      'flor': p.flor,
      'estado': 'jugando',
      'ganador': null,
      'cargadaPor': miNombre,
      'cargadaPorUid': yo.uid,
      'creada': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  static Future<void> abandonarPartida(String r, String id) =>
      _sub(r, 'partidas').doc(id).delete();

  /// Suma (o resta) puntos dentro de una transacción para que dos
  /// teléfonos anotando a la vez no se pisen.
  static Future<void> sumar(String r, String id, String lado, int n) {
    final ref = _sub(r, 'partidas').doc(id);
    return _fs.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final m = snap.data();
      if (m == null) return;
      final objetivo = (m['objetivo'] ?? 30) as int;
      final campo = lado == 'A' ? 'puntosA' : 'puntosB';
      final otro = lado == 'A' ? 'puntosB' : 'puntosA';
      final actual = (m[campo] ?? 0) as int;
      final rival = (m[otro] ?? 0) as int;
      // Con la partida terminada solo se permite corregir hacia abajo.
      if (m['estado'] == 'terminada' && n > 0) return;
      final nuevo = (actual + n).clamp(0, objetivo);
      final datos = <String, dynamic>{campo: nuevo};
      if (nuevo >= objetivo) {
        datos['estado'] = 'terminada';
        datos['ganador'] = lado;
        datos['terminada'] = FieldValue.serverTimestamp();
      } else if (rival < objetivo) {
        datos['estado'] = 'jugando';
        datos['ganador'] = null;
      }
      tx.update(ref, datos);
    });
  }
}
