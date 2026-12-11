import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/comunes.dart';

String errorAuth(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'Ese email no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Ya hay una cuenta con ese email. Probá ingresar.';
      case 'weak-password':
        return 'La contraseña tiene que tener al menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sin conexión. Revisá internet.';
      case 'web-context-canceled':
      case 'canceled':
        return 'Se canceló el ingreso.';
    }
    return e.message ?? 'No se pudo ingresar (${e.code}).';
  }
  return 'No se pudo ingresar.';
}

class IngresarScreen extends StatefulWidget {
  const IngresarScreen({super.key});
  @override
  State<IngresarScreen> createState() => _IngresarScreenState();
}

class _IngresarScreenState extends State<IngresarScreen> {
  bool _conEmail = false, _crear = false, _cargando = false;
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _clave = TextEditingController();
  String? _error;

  Future<void> _hacer(Future<void> Function() f) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (mounted) setState(() => _error = errorAuth(e));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _google() => _hacer(() async {
        await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
      });

  Future<void> _conMail() => _hacer(() async {
        final auth = FirebaseAuth.instance;
        final email = _email.text.trim(), clave = _clave.text;
        if (_crear) {
          final nombre = _nombre.text.trim();
          if (nombre.isEmpty) {
            throw FirebaseAuthException(
                code: 'x', message: 'Poné tu nombre o apodo.');
          }
          final cred = await auth.createUserWithEmailAndPassword(
              email: email, password: clave);
          await cred.user!.updateDisplayName(nombre);
          await cred.user!.reload();
        } else {
          await auth.signInWithEmailAndPassword(email: email, password: clave);
        }
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const Guarda(),
          Expanded(
            child: Stack(children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                children: [
                  const Center(child: Logo(size: 120)),
                  const SizedBox(height: 16),
                  Text('Truco\nSaint Teresa',
                      textAlign: TextAlign.center, style: rye(30)),
                  const SizedBox(height: 12),
                  const Text(
                      'Anotá los porotos con tu ronda de amigos. '
                      'Todos ven y cargan las mismas partidas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: C.muted)),
                  const SizedBox(height: 28),
                  if (!_conEmail) ...[
                    FilledButton.icon(
                      onPressed: _cargando ? null : _google,
                      icon: const Icon(Icons.login),
                      label: const Text('Seguir con Google'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _cargando
                          ? null
                          : () => setState(() => _conEmail = true),
                      icon: const Icon(Icons.mail_outline),
                      label: const Text('Entrar con email'),
                    ),
                  ] else ...[
                    if (_crear) ...[
                      TextField(
                          controller: _nombre,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              labelText: 'Nombre o apodo')),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email')),
                    const SizedBox(height: 12),
                    TextField(
                        controller: _clave,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Contraseña')),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _cargando ? null : _conMail,
                      child: Text(_crear ? 'Crear cuenta' : 'Ingresar'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _crear = !_crear),
                      child: Text(_crear
                          ? 'Ya tengo cuenta, quiero ingresar'
                          : 'No tengo cuenta, quiero crear una'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _conEmail = false),
                      child: const Text('Volver'),
                    ),
                  ],
                  if (_cargando)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Center(
                          child: CircularProgressIndicator(color: C.gold)),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFE59A8E))),
                    ),
                ],
              ),
              const Positioned(top: 12, right: 12, child: BotonActualizar()),
            ]),
          ),
        ]),
      ),
    );
  }
}
