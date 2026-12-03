import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';

const tinta = Color(0xFF2B2135);
const _rosado = Color(0xFFFF9EC4);
const _rosadoOscuro = Color(0xFFF2709F);
const _rojoJockey = Color(0xFFE63946);
const _oro = Color(0xFFFFC93C);

/// El chancho choro: jockey al revés, cadena de oro y fósforo en la boca.
/// Se dibuja entero con código (sin assets) y se anima según su ánimo.
class Chancho extends StatefulWidget {
  final Animo animo;
  final double size;

  /// Cuando cambia, el chancho pega un salto (nueva reacción).
  final Object? saltoKey;
  final VoidCallback? onTap;

  const Chancho({super.key, required this.animo, this.size = 200, this.saltoKey, this.onTap});

  @override
  State<Chancho> createState() => _ChanchoState();
}

class _ChanchoState extends State<Chancho> with TickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(vsync: this, duration: const Duration(seconds: 60))
    ..repeat();
  late final AnimationController _salto = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  @override
  void didUpdateWidget(covariant Chancho old) {
    super.didUpdateWidget(old);
    if (old.saltoKey != widget.saltoKey || old.animo != widget.animo) {
      _salto.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    _salto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Chancho ${widget.animo.name}',
      child: GestureDetector(
        onTap: () {
          _salto.forward(from: 0);
          widget.onTap?.call();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_reloj, _salto]),
          builder: (context, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: _ChanchoPainter(
              animo: widget.animo,
              t: _reloj.value * 60,
              salto: Curves.easeOut.transform(_salto.value),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChanchoPainter extends CustomPainter {
  final Animo animo;
  final double t;
  final double salto;

  _ChanchoPainter({required this.animo, required this.t, required this.salto});

  late double s;
  Offset p(double x, double y) => Offset(x * s, y * s);
  Rect r(double cx, double cy, double w, double h) => Rect.fromCenter(center: p(cx, cy), width: w * s, height: h * s);

  Paint get _borde => Paint()
    ..color = tinta
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.022
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _relleno(Color c) => Paint()..color = c;

  void _forma(Canvas c, Path path, Color color) {
    c.drawPath(path, _relleno(color));
    c.drawPath(path, _borde);
  }

  @override
  void paint(Canvas canvas, Size size) {
    s = size.width;
    final respira = sin(t * 2 * pi / 2.4) * 0.015;
    final brinco = -sin(salto * pi) * 0.09;
    final temblor = animo == Animo.enojado ? sin(t * 40) * 0.004 : 0.0;

    // Sombra en el piso
    canvas.drawOval(r(0.5, 0.965, 0.5 * (1 + brinco * 2), 0.05), _relleno(Colors.black.withValues(alpha: 0.12)));

    canvas.save();
    canvas.translate((temblor) * s, brinco * s);
    canvas.translate(s * 0.5, s * 0.95);
    canvas.scale(1 + respira, 1 - respira);
    if (animo == Animo.desmayado) canvas.rotate(-0.12);
    canvas.translate(-s * 0.5, -s * 0.95);

    var piel = _rosado;
    if (animo == Animo.enojado) {
      piel = Color.lerp(_rosado, const Color(0xFFFF5A5F), 0.45 + 0.15 * sin(t * 6))!;
    } else if (animo == Animo.desmayado) {
      piel = Color.lerp(_rosado, const Color(0xFFD9C3E0), 0.5)!;
    }

    _cola(canvas, piel);
    _patas(canvas);
    _orejas(canvas, piel);

    // Cuerpo
    _forma(canvas, Path()..addOval(r(0.5, 0.6, 0.74, 0.6)), piel);

    // Mejillas
    canvas.drawOval(r(0.27, 0.66, 0.1, 0.06), _relleno(_rosadoOscuro.withValues(alpha: 0.45)));
    canvas.drawOval(r(0.73, 0.66, 0.1, 0.06), _relleno(_rosadoOscuro.withValues(alpha: 0.45)));

    _jockey(canvas);
    _ojos(canvas, piel);
    _cejas(canvas);

    // Hocico
    _forma(canvas, Path()..addOval(r(0.5, 0.665, 0.27, 0.17)), _rosadoOscuro);
    canvas.drawOval(r(0.45, 0.665, 0.042, 0.065), _relleno(tinta));
    canvas.drawOval(r(0.55, 0.665, 0.042, 0.065), _relleno(tinta));

    _boca(canvas);
    _cadena(canvas);
    canvas.restore();

    _efectos(canvas);
  }

  void _cola(Canvas c, Color piel) {
    final path = Path()
      ..moveTo(0.84 * s, 0.66 * s)
      ..cubicTo(0.96 * s, 0.62 * s, 0.97 * s, 0.5 * s, 0.9 * s, 0.52 * s)
      ..cubicTo(0.84 * s, 0.54 * s, 0.88 * s, 0.62 * s, 0.95 * s, 0.58 * s);
    c.drawPath(
      path,
      Paint()
        ..color = tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      path,
      Paint()
        ..color = piel
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.026
        ..strokeCap = StrokeCap.round,
    );
  }

  void _patas(Canvas c) {
    for (final x in [0.35, 0.65]) {
      final rr = RRect.fromRectAndRadius(r(x, 0.9, 0.12, 0.13), Radius.circular(s * 0.04));
      c.drawRRect(rr, _relleno(_rosadoOscuro));
      c.drawRRect(rr, _borde);
      c.drawLine(p(x, 0.93), p(x, 0.965), _borde..strokeWidth = s * 0.012);
    }
  }

  void _orejas(Canvas c, Color piel) {
    for (final lado in [-1.0, 1.0]) {
      final cx = 0.5 + lado * 0.3;
      final path = Path()
        ..moveTo((cx - lado * 0.07) * s, 0.42 * s)
        ..quadraticBezierTo((cx + lado * 0.06) * s, 0.36 * s, (cx + lado * 0.1) * s, 0.24 * s)
        ..quadraticBezierTo((cx - lado * 0.02) * s, 0.27 * s, (cx - lado * 0.12) * s, 0.33 * s)
        ..close();
      _forma(c, path, piel);
      final dentro = Path()
        ..moveTo((cx - lado * 0.04) * s, 0.38 * s)
        ..quadraticBezierTo((cx + lado * 0.04) * s, 0.34 * s, (cx + lado * 0.07) * s, 0.28 * s)
        ..quadraticBezierTo((cx - lado * 0.01) * s, 0.3 * s, (cx - lado * 0.07) * s, 0.34 * s)
        ..close();
      c.drawPath(dentro, _relleno(_rosadoOscuro));
    }
  }

  void _jockey(Canvas c) {
    // Visera hacia atrás (asoma por arriba a la derecha)
    final visera = Path()
      ..moveTo(0.62 * s, 0.24 * s)
      ..quadraticBezierTo(0.8 * s, 0.13 * s, 0.86 * s, 0.17 * s)
      ..quadraticBezierTo(0.84 * s, 0.24 * s, 0.7 * s, 0.3 * s)
      ..close();
    _forma(c, visera, const Color(0xFFB5232F));
    // Copa
    final copa = Path()
      ..moveTo(0.26 * s, 0.41 * s)
      ..arcTo(r(0.5, 0.41, 0.48, 0.42), pi, pi, false)
      ..quadraticBezierTo(0.5 * s, 0.45 * s, 0.26 * s, 0.41 * s)
      ..close();
    _forma(c, copa, _rojoJockey);
    // Costuras y botón
    c.drawLine(p(0.5, 0.2), p(0.5, 0.435), _borde..strokeWidth = s * 0.01);
    c.drawCircle(p(0.5, 0.2), s * 0.022, _relleno(_rojoJockey));
    c.drawCircle(p(0.5, 0.2), s * 0.022, _borde..strokeWidth = s * 0.014);
    // Logo "$" en la copa
    final tp = TextPainter(
      text: TextSpan(
        text: r'$',
        style: TextStyle(color: _oro, fontSize: s * 0.11, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, p(0.38, 0.27) - Offset(tp.width / 2, tp.height / 2));
  }

  bool get _parpadeando => (t % 3.7) < 0.13;

  void _ojos(Canvas c, Color piel) {
    final mirada = Offset(sin(t * 0.8) * 0.012 * s, 0);
    for (final lado in [-1.0, 1.0]) {
      final cx = 0.5 + lado * 0.13;
      const cy = 0.51;
      switch (animo) {
        case Animo.desmayado:
          final b = _borde..strokeWidth = s * 0.022;
          c.drawLine(p(cx - 0.035, cy - 0.035), p(cx + 0.035, cy + 0.035), b);
          c.drawLine(p(cx - 0.035, cy + 0.035), p(cx + 0.035, cy - 0.035), b);
          continue;
        case Animo.celebrando:
          final path = Path()
            ..moveTo((cx - 0.04) * s, (cy + 0.015) * s)
            ..quadraticBezierTo(cx * s, (cy - 0.05) * s, (cx + 0.04) * s, (cy + 0.015) * s);
          c.drawPath(path, _borde..strokeWidth = s * 0.024);
          continue;
        default:
          break;
      }
      if (_parpadeando) {
        c.drawLine(p(cx - 0.04, cy), p(cx + 0.04, cy), _borde..strokeWidth = s * 0.02);
        continue;
      }
      final ojo = r(cx, cy, 0.105, 0.115);
      c.drawOval(ojo, _relleno(Colors.white));
      final pupila = animo == Animo.sudando ? 0.026 : 0.034;
      c.drawCircle(p(cx, cy + 0.008) + mirada, s * pupila, _relleno(tinta));
      c.drawCircle(p(cx + 0.012, cy - 0.006) + mirada, s * 0.009, _relleno(Colors.white));
      // Párpados: el choro mira medio de lado, el enojado en diagonal
      if (animo == Animo.choro || animo == Animo.enojado) {
        c.save();
        c.clipPath(Path()..addOval(ojo));
        final cae = animo == Animo.enojado ? 0.03 : 0.0;
        final parpado = Path()
          ..moveTo((cx - 0.07) * s, (cy - 0.08) * s)
          ..lineTo((cx + 0.07) * s, (cy - 0.08) * s)
          ..lineTo((cx + 0.07) * s, (cy - 0.012 + (lado < 0 ? cae : -cae)) * s)
          ..lineTo((cx - 0.07) * s, (cy - 0.012 + (lado < 0 ? -cae : cae)) * s)
          ..close();
        c.drawPath(parpado, _relleno(piel));
        c.restore();
        c.drawLine(
          p(cx - 0.055, cy - 0.012 + (lado < 0 ? -cae : cae)),
          p(cx + 0.055, cy - 0.012 + (lado < 0 ? cae : -cae)),
          _borde..strokeWidth = s * 0.016,
        );
      }
      c.drawOval(ojo, _borde..strokeWidth = s * 0.016);
    }
  }

  void _cejas(Canvas c) {
    final b = _borde..strokeWidth = s * 0.024;
    void ceja(double x1, double y1, double x2, double y2) => c.drawLine(p(x1, y1), p(x2, y2), b);
    switch (animo) {
      case Animo.choro:
        ceja(0.31, 0.435, 0.42, 0.44);
        final arco = Path()
          ..moveTo(0.58 * s, 0.43 * s)
          ..quadraticBezierTo(0.64 * s, 0.39 * s, 0.7 * s, 0.42 * s);
        c.drawPath(arco, b);
      case Animo.feliz:
      case Animo.celebrando:
        for (final lado in [-1.0, 1.0]) {
          final cx = 0.5 + lado * 0.13;
          final arco = Path()
            ..moveTo((cx - 0.05) * s, 0.43 * s)
            ..quadraticBezierTo(cx * s, 0.395 * s, (cx + 0.05) * s, 0.43 * s);
          c.drawPath(arco, b);
        }
      case Animo.sudando:
        ceja(0.31, 0.445, 0.42, 0.415);
        ceja(0.58, 0.415, 0.69, 0.445);
      case Animo.enojado:
        ceja(0.3, 0.41, 0.43, 0.455);
        ceja(0.57, 0.455, 0.7, 0.41);
      case Animo.desmayado:
        break;
    }
  }

  void _boca(Canvas c) {
    final b = _borde..strokeWidth = s * 0.02;
    const y = 0.785;
    switch (animo) {
      case Animo.feliz:
        final path = Path()
          ..moveTo(0.43 * s, y * s)
          ..quadraticBezierTo(0.5 * s, (y + 0.05) * s, 0.57 * s, y * s);
        c.drawPath(path, b);
      case Animo.choro:
        // Sonrisa chueca + fósforo
        final path = Path()
          ..moveTo(0.44 * s, (y + 0.005) * s)
          ..quadraticBezierTo(0.51 * s, (y + 0.02) * s, 0.57 * s, (y - 0.012) * s);
        c.drawPath(path, b);
        final palo = Paint()
          ..color = const Color(0xFFF4D6A0)
          ..strokeWidth = s * 0.016
          ..strokeCap = StrokeCap.round;
        final ang = sin(t * 1.3) * 0.03;
        c.drawLine(p(0.555, y - 0.008), p(0.68, y - 0.04 + ang), palo);
        c.drawCircle(p(0.68, y - 0.04 + ang), s * 0.014, _relleno(const Color(0xFFD62828)));
      case Animo.sudando:
        final path = Path()..moveTo(0.43 * s, y * s);
        for (var i = 0; i < 4; i++) {
          path.relativeQuadraticBezierTo(0.0175 * s, (i.isEven ? -0.02 : 0.02) * s, 0.035 * s, 0);
        }
        c.drawPath(path, b);
      case Animo.enojado:
        final path = Path()
          ..moveTo(0.43 * s, (y + 0.02) * s)
          ..quadraticBezierTo(0.5 * s, (y - 0.03) * s, 0.57 * s, (y + 0.02) * s);
        c.drawPath(path, b);
      case Animo.celebrando:
        final path = Path()
          ..moveTo(0.42 * s, (y - 0.01) * s)
          ..quadraticBezierTo(0.5 * s, (y - 0.015) * s, 0.58 * s, (y - 0.01) * s)
          ..quadraticBezierTo(0.5 * s, (y + 0.1) * s, 0.42 * s, (y - 0.01) * s)
          ..close();
        c.drawPath(path, _relleno(const Color(0xFF5A1F35)));
        c.drawOval(r(0.5, y + 0.045, 0.06, 0.035), _relleno(const Color(0xFFFF6B8A)));
        c.drawPath(path, b);
      case Animo.desmayado:
        c.drawOval(r(0.5, y + 0.005, 0.06, 0.045), _relleno(const Color(0xFF5A1F35)));
        c.drawOval(r(0.5, y + 0.005, 0.06, 0.045), b);
        final lengua = RRect.fromRectAndRadius(r(0.52, y + 0.045, 0.045, 0.06), Radius.circular(s * 0.02));
        c.drawRRect(lengua, _relleno(const Color(0xFFFF6B8A)));
        c.drawRRect(lengua, b..strokeWidth = s * 0.012);
    }
  }

  void _cadena(Canvas c) {
    final eslabon = _relleno(_oro);
    final borde = _borde..strokeWidth = s * 0.008;
    for (var i = 0; i <= 12; i++) {
      final u = i / 12;
      // Curva colgando sobre el pecho
      final x = 0.3 + 0.4 * u;
      final y = 0.82 + 0.07 * sin(u * pi);
      c.drawCircle(p(x, y), s * 0.016, eslabon);
      c.drawCircle(p(x, y), s * 0.016, borde);
    }
    c.drawCircle(p(0.5, 0.905), s * 0.045, eslabon);
    c.drawCircle(p(0.5, 0.905), s * 0.045, _borde..strokeWidth = s * 0.012);
    final tp = TextPainter(
      text: TextSpan(
        text: r'$',
        style: TextStyle(color: tinta, fontSize: s * 0.06, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, p(0.5, 0.905) - Offset(tp.width / 2, tp.height / 2));
  }

  void _efectos(Canvas c) {
    switch (animo) {
      case Animo.sudando:
        for (final (x, y0, fase) in [(0.83, 0.38, 0.0), (0.16, 0.44, 0.5)]) {
          final u = ((t / 1.3) + fase) % 1.0;
          final pos = p(x, y0 + u * 0.12);
          final gota = Path()
            ..moveTo(pos.dx, pos.dy - s * 0.035)
            ..quadraticBezierTo(pos.dx + s * 0.028, pos.dy, pos.dx, pos.dy + s * 0.012)
            ..quadraticBezierTo(pos.dx - s * 0.028, pos.dy, pos.dx, pos.dy - s * 0.035);
          c.drawPath(gota, _relleno(const Color(0xFF7FD1FF).withValues(alpha: 1 - u)));
          c.drawPath(
            gota,
            _borde
              ..color = tinta.withValues(alpha: 1 - u)
              ..strokeWidth = s * 0.008,
          );
        }
      case Animo.enojado:
        for (final (x, fase) in [(0.12, 0.0), (0.88, 0.4)]) {
          final u = ((t / 1.1) + fase) % 1.0;
          c.drawCircle(
            p(x + sin(u * 6) * 0.015, 0.3 - u * 0.18),
            s * (0.03 + u * 0.03),
            _relleno(Colors.grey.withValues(alpha: 0.55 * (1 - u))),
          );
        }
      case Animo.celebrando:
        final colores = [_oro, const Color(0xFF2EC4B6), _rojoJockey, const Color(0xFF9B5DE5), Colors.white];
        for (var i = 0; i < 16; i++) {
          final semilla = (i * 97 % 53) / 53;
          final u = ((t / 2.2) + semilla) % 1.0;
          final x = 0.06 + 0.88 * ((i * 37 % 16) / 16);
          final pos = p(x + sin(t * 2 + i) * 0.02, -0.02 + u * 0.75);
          c.save();
          c.translate(pos.dx, pos.dy);
          c.rotate(t * 3 + i);
          c.drawRect(
            Rect.fromCenter(center: Offset.zero, width: s * 0.03, height: s * 0.016),
            _relleno(colores[i % colores.length].withValues(alpha: 1 - u * 0.6)),
          );
          c.restore();
        }
      case Animo.desmayado:
        for (var i = 0; i < 3; i++) {
          final a = t * 2.5 + i * 2 * pi / 3;
          final pos = p(0.5 + cos(a) * 0.2, 0.13 + sin(a) * 0.05);
          final estrella = Path();
          for (var k = 0; k < 10; k++) {
            final radio = (k.isEven ? 0.04 : 0.017) * s;
            final ang = -pi / 2 + k * pi / 5 + t * 2;
            final punto = pos + Offset(cos(ang) * radio, sin(ang) * radio);
            k == 0 ? estrella.moveTo(punto.dx, punto.dy) : estrella.lineTo(punto.dx, punto.dy);
          }
          estrella.close();
          _forma(c, estrella, _oro);
        }
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ChanchoPainter old) => true;
}
