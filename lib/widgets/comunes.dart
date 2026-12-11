import 'package:material_ui/material_ui.dart';

import '../services/update.dart';
import '../theme.dart';

/// Guarda pampa: zigzag rojo y negro sobre crema.
class Guarda extends StatelessWidget {
  const Guarda({super.key, this.alto = 14});
  final double alto;
  @override
  Widget build(BuildContext context) => SizedBox(
      height: alto,
      width: double.infinity,
      child: CustomPaint(painter: _GuardaPainter()));
}

class _GuardaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = C.text);
    final rojo = Paint()..color = C.red;
    final negro = Paint()..color = C.nav;
    final w = s.height;
    for (double x = -w / 2; x < s.width; x += w) {
      canvas.drawPath(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x + w, 0)
            ..lineTo(x + w / 2, s.height / 2)
            ..close(),
          rojo);
      canvas.drawPath(
          Path()
            ..moveTo(x + w / 2, s.height)
            ..lineTo(x + w * 1.5, s.height)
            ..lineTo(x + w, s.height / 2)
            ..close(),
          negro);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 36});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: C.gold, width: size > 60 ? 3 : 2),
          image: const DecorationImage(
            image: AssetImage('assets/logo.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment(0, -0.4),
          ),
        ),
      );
}

class BotonActualizar extends StatelessWidget {
  const BotonActualizar({super.key});
  @override
  Widget build(BuildContext context) => IconButton.outlined(
        tooltip: 'Buscar actualización',
        onPressed: () => buscarActualizacion(context),
        icon: const Icon(Icons.refresh, color: C.gold),
        style: IconButton.styleFrom(
          backgroundColor: C.surface,
          side: const BorderSide(color: C.border),
          minimumSize: const Size(44, 44),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}

/// Barra superior: guarda + logo + nombre + botón de actualizar.
PreferredSizeWidget barraApp() => PreferredSize(
      preferredSize: const Size.fromHeight(74),
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          const Guarda(),
          Container(
            height: 60,
            padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF4A3624)))),
            child: Row(children: [
              const Logo(),
              const SizedBox(width: 10),
              Expanded(child: Text('Truco Saint Teresa', style: rye(17))),
              const BotonActualizar(),
            ]),
          ),
        ]),
      ),
    );

class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: C.surface, borderRadius: BorderRadius.circular(14)),
        child: child,
      );
}

class Titulo extends StatelessWidget {
  const Titulo(this.texto, {super.key, this.sub});
  final String texto;
  final String? sub;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texto, style: rye(26)),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(sub!, style: muted13),
          ],
        ],
      );
}

/// Grupo de opciones tipo "pastillas" (15 / 30 / 100, etc.).
class Pastillas<T> extends StatelessWidget {
  const Pastillas(
      {super.key,
      required this.opciones,
      required this.valor,
      required this.onCambio,
      this.alto = 44});
  final List<(T, String)> opciones;
  final T valor;
  final ValueChanged<T> onCambio;
  final double alto;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: C.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            for (final (v, label) in opciones)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: v == valor ? C.gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => onCambio(v),
                      child: SizedBox(
                        height: alto,
                        child: Center(
                          child: Text(label,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: v == valor ? C.nav : C.text)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Un cuadradito de 5 fósforos: 4 lados y la diagonal.
class Fosforos extends StatelessWidget {
  const Fosforos(this.cantidad, {super.key});
  final int cantidad;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 46,
      height: 46,
      child: CustomPaint(painter: _FosforosPainter(cantidad)));
}

class _FosforosPainter extends CustomPainter {
  _FosforosPainter(this.n);
  final int n;
  @override
  void paint(Canvas canvas, Size s) {
    const m = 5.0;
    final a = Offset(m, m), b = Offset(s.width - m, m);
    final c = Offset(s.width - m, s.height - m), d = Offset(m, s.height - m);
    // (inicio, cabeza)
    final palos = [(a, b), (b, c), (c, d), (d, a), (d, b)];
    for (var i = 0; i < 5; i++) {
      final on = i < n;
      final (p, q) = palos[i];
      final palo = Paint()
        ..color = C.wood.withValues(alpha: on ? 1 : 0.1)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p, q, palo);
      if (on) canvas.drawCircle(q, 4, Paint()..color = C.head);
    }
  }

  @override
  bool shouldRepaint(covariant _FosforosPainter old) => old.n != n;
}

String fechaCorta(DateTime f) {
  final hoy = DateTime.now();
  final d = DateTime(hoy.year, hoy.month, hoy.day)
      .difference(DateTime(f.year, f.month, f.day))
      .inDays;
  if (d == 0) return 'hoy';
  if (d == 1) return 'ayer';
  return '${f.day}/${f.month}';
}
