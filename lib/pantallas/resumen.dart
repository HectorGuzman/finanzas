import 'dart:math';

import 'package:flutter/material.dart';

import '../chancho.dart';
import '../frases.dart';
import '../models.dart';
import '../ui.dart';

class ResumenPantalla extends StatelessWidget {
  const ResumenPantalla({super.key});

  String _veredicto(Animo a) => switch (a) {
    Animo.feliz => 'Vai filete este mes. Gastando menos de la mitad de lo que entra. Así me gusta.',
    Animo.choro => 'Vai bien, pero no te agrandí. Todavía queda mes.',
    Animo.sudando => 'Ojo, compare: ya te gastaste casi todo lo que entró. Frena un poco.',
    Animo.desmayado => 'Te gastaste más de lo que entró. Me desmayé. Literal.',
    _ => 'Cuéntame más y te digo cómo vai.',
  };

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final porCat = store.gastoPorCategoria;
    final total = store.gastosMes;
    final vicio = porCat.where((e) => e.key.vicio).firstOrNull;
    final foco = vicio ?? porCat.firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            'Tu ${nombreMes(DateTime.now())}',
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: tinta),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: caja(color: const Color(0xFFD7F5EE)),
          child: Row(
            children: [
              Chancho(animo: store.animoDelMes, size: 96),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _veredicto(store.animoDelMes),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, height: 1.3),
                ),
              ),
            ],
          ),
        ),
        Titulo('¿En qué se te fue?'),
        if (porCat.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: caja(),
            child: const Text(
              'Nada todavía este mes. Anota tus gastos y aquí te muestro el desglose.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: caja(),
            child: Column(
              children: [
                SizedBox(
                  height: 190,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => CustomPaint(
                          size: const Size.square(190),
                          painter: _Dona([for (final e in porCat) (e.key.color, e.value / total)], v),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Gastaste',
                            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black54),
                          ),
                          Text(plataCorta(total), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final e in porCat)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icono(e.key.icono, color: e.key.color, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(e.key.nombre, style: const TextStyle(fontWeight: FontWeight.w800)),
                                  ),
                                  Text(plata(e.value), style: const TextStyle(fontWeight: FontWeight.w900)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              BarraProgreso(valor: e.value / total, color: e.key.color, alto: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        Titulo('Consejo del chancho'),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: caja(color: const Color(0xFFFFE8F1)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_rounded, color: Color(0xFFF2A900), size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  consejoPara(foco?.key.id),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dona extends CustomPainter {
  final List<(Color, double)> partes;
  final double progreso;
  _Dona(this.partes, this.progreso);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final grosor = size.width * 0.17;
    final arco = rect.deflate(grosor / 2 + 2);
    var inicio = -pi / 2;
    for (final (color, frac) in partes) {
      final barrido = frac * 2 * pi * progreso;
      canvas.drawArc(
        arco,
        inicio,
        barrido,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor,
      );
      inicio += barrido;
    }
    final borde = Paint()
      ..color = tinta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(rect.center, arco.width / 2 + grosor / 2, borde);
    canvas.drawCircle(rect.center, arco.width / 2 - grosor / 2, borde);
  }

  @override
  bool shouldRepaint(covariant _Dona old) => old.progreso != progreso || old.partes != partes;
}
