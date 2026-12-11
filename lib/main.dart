import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/apodo.dart';
import 'screens/ingresar.dart';
import 'screens/rondas.dart';
import 'screens/shell.dart';
import 'services/db.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TrucoApp());
}

class TrucoApp extends StatelessWidget {
  const TrucoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Truco Saint Teresa',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const _Cargando();
            }
            if (snap.data == null) return const IngresarScreen();
            return const _ElegirRonda();
          },
        ),
      );
}

class _ElegirRonda extends StatelessWidget {
  const _ElegirRonda();
  @override
  Widget build(BuildContext context) => StreamBuilder<Map<String, dynamic>>(
        stream: Db.perfil(),
        builder: (context, snap) {
          if (!snap.hasData) return const _Cargando();
          final perfil = snap.data!;
          Db.apodo = perfil['apodo'] as String?;
          // La primera vez, cada uno elige cómo quiere que lo vean.
          if (Db.apodo == null || Db.apodo!.trim().isEmpty) {
            return const ApodoScreen();
          }
          final id = perfil['rondaActual'] as String?;
          if (id == null) return const RondasScreen();
          return Shell(key: ValueKey(id), rondaId: id);
        },
      );
}

class _Cargando extends StatelessWidget {
  const _Cargando();
  @override
  Widget build(BuildContext context) => const Scaffold(
      body: Center(child: CircularProgressIndicator(color: C.gold)));
}
