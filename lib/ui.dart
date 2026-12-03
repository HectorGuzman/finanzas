import 'dart:async';

import 'package:flutter/material.dart';

import 'chancho.dart';
import 'models.dart';
import 'store.dart';

const crema = Color(0xFFFFF4E6);
const rosa = Color(0xFFFF7AAC);
const verde = Color(0xFF14A38B);
const rojo = Color(0xFFE5484D);
const amarillo = Color(0xFFFFC93C);

/// Estilo "caricatura": borde grueso y sombra dura desplazada.
BoxDecoration caja({Color color = Colors.white, double radio = 22, double sombra = 4}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radio),
  border: Border.all(color: tinta, width: 2.5),
  boxShadow: [BoxShadow(color: tinta, offset: Offset(sombra, sombra))],
);

class StoreScope extends InheritedNotifier<ChanchitoStore> {
  const StoreScope({super.key, required ChanchitoStore store, required super.child}) : super(notifier: store);

  static ChanchitoStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

/// Botón con estilo caricatura que se "hunde" al apretarlo.
class BotonChoro extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets padding;
  final double radio;

  const BotonChoro({
    super.key,
    required this.child,
    this.onTap,
    this.color = amarillo,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.radio = 16,
  });

  @override
  State<BotonChoro> createState() => _BotonChoroState();
}

class _BotonChoroState extends State<BotonChoro> {
  bool _abajo = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _abajo = true),
      onTapCancel: () => setState(() => _abajo = false),
      onTapUp: (_) => setState(() => _abajo = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(_abajo ? 3 : 0, _abajo ? 3 : 0, 0),
        padding: widget.padding,
        decoration: caja(color: widget.color, radio: widget.radio, sombra: _abajo ? 1 : 4),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontWeight: FontWeight.w900, color: tinta, fontSize: 16),
          child: Center(widthFactor: 1, heightFactor: 1, child: widget.child),
        ),
      ),
    );
  }
}

/// El chancho con su globo de diálogo, conectado al estado.
class ChanchoConGlobo extends StatefulWidget {
  final double size;
  final bool horizontal;
  const ChanchoConGlobo({super.key, this.size = 190, this.horizontal = false});

  @override
  State<ChanchoConGlobo> createState() => _ChanchoConGloboState();
}

class _ChanchoConGloboState extends State<ChanchoConGlobo> {
  static const _duracionReaccion = Duration(seconds: 6);
  Timer? _timer;
  DateTime? _programadoPara;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Animo _animo(ChanchitoStore store) {
    final r = store.reaccion;
    final vence = r.en.add(_duracionReaccion);
    if (r.animo != null && DateTime.now().isBefore(vence)) {
      if (_programadoPara != vence) {
        _programadoPara = vence;
        _timer?.cancel();
        _timer = Timer(vence.difference(DateTime.now()), () {
          if (mounted) setState(() {});
        });
      }
      return r.animo!;
    }
    return store.animoDelMes;
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final animo = _animo(store);
    final globo = AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, a) => ScaleTransition(
        scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
        alignment: widget.horizontal ? Alignment.centerLeft : Alignment.bottomCenter,
        child: FadeTransition(opacity: a, child: child),
      ),
      child: _Globo(key: ValueKey(store.reaccion.en), texto: store.reaccion.texto, colaAbajo: !widget.horizontal),
    );
    final chancho = Chancho(animo: animo, size: widget.size, saltoKey: store.reaccion.en, onTap: store.tocarChancho);
    if (widget.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          chancho,
          const SizedBox(width: 6),
          Expanded(child: globo),
        ],
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [globo, const SizedBox(height: 4), chancho]);
  }
}

class _Globo extends StatelessWidget {
  final String texto;
  final bool colaAbajo;
  const _Globo({super.key, required this.texto, required this.colaAbajo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: caja(radio: 18, sombra: 3),
      child: Text(
        texto,
        textAlign: colaAbajo ? TextAlign.center : TextAlign.left,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: tinta, height: 1.3),
      ),
    );
  }
}

class Titulo extends StatelessWidget {
  final String texto;
  final Widget? trailing;
  const Titulo(this.texto, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: tinta),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class BarraProgreso extends StatelessWidget {
  final double valor;
  final Color color;
  final double alto;
  const BarraProgreso({super.key, required this.valor, this.color = verde, this.alto = 18});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: alto,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(alto),
        border: Border.all(color: tinta, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: valor.clamp(0, 1)),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (_, v, _) => FractionallySizedBox(
            widthFactor: v.clamp(0, 1),
            child: Container(color: color),
          ),
        ),
      ),
    );
  }
}

class Icono extends StatelessWidget {
  final IconData icono;
  final Color color;
  final double size;
  const Icono(this.icono, {super.key, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.25),
      shape: BoxShape.circle,
      border: Border.all(color: tinta, width: 2),
    ),
    child: Icon(icono, size: size * 0.55, color: Color.lerp(color, tinta, 0.35)),
  );
}
