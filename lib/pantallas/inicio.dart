import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../chancho.dart';
import '../models.dart';
import '../parser.dart';
import '../store.dart';
import '../ui.dart';

class InicioPantalla extends StatelessWidget {
  const InicioPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final grupos = <String, List<Movimiento>>{};
    for (final m in store.movimientos.take(40)) {
      grupos.putIfAbsent(fechaCorta(m.fecha), () => []).add(m);
    }
    return Column(
      children: [
        const _Encabezado(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: ChanchoConGlobo(size: 190)),
              const SizedBox(height: 14),
              const _TarjetaMes(),
              Titulo(
                'Movimientos',
                trailing: Text(
                  '${store.delMes.length} este mes',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54),
                ),
              ),
              if (store.movimientos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: caja(color: const Color(0xFFFFE8F1)),
                  child: const Text(
                    'Todavía no anotas nada.\nAprieta el micrófono y di algo como:\n“gasté 30 lucas en bencina”\n“me llegó el sueldo, 2 palos 800”',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700, height: 1.5),
                  ),
                ),
              for (final e in grupos.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
                  child: Text(
                    e.key.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.2,
                      color: Colors.black45,
                    ),
                  ),
                ),
                for (final m in e.value) _FilaMovimiento(m),
              ],
            ],
          ),
        ),
        const _BarraEntrada(),
      ],
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
      child: Row(
        children: [
          const Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                'Chanchito',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: tinta, letterSpacing: -0.5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SelectorPicante(valor: store.picante, onChanged: store.setPicante),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: tinta),
            onSelected: (v) => v == 'ejemplo' ? store.cargarEjemplo() : _confirmarBorrado(context, store),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ejemplo', child: Text('Cargar datos de ejemplo')),
              PopupMenuItem(value: 'borrar', child: Text('Borrar todo')),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmarBorrado(BuildContext context, ChanchitoStore store) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar todo?'),
        content: const Text('Se borran todos tus movimientos y metas de este teléfono. No se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              store.borrarTodo();
              Navigator.pop(ctx);
            },
            child: const Text('Borrar', style: TextStyle(color: rojo)),
          ),
        ],
      ),
    );
  }
}

class _SelectorPicante extends StatelessWidget {
  final int valor;
  final ValueChanged<int> onChanged;
  const _SelectorPicante({required this.valor, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nivel de picante $valor de 3',
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: caja(radio: 14, sombra: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 3; i++)
              GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                  decoration: BoxDecoration(
                    color: i <= valor ? const Color(0xFFFFD6D6) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Opacity(
                    opacity: i <= valor ? 1 : 0.3,
                    child: const Icon(Icons.local_fire_department_rounded, color: rojo, size: 22),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaMes extends StatelessWidget {
  const _TarjetaMes();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final mes = nombreMes(DateTime.now());
    final saldo = store.saldoMes;
    final uso = store.ingresosMes == 0 ? (store.gastosMes > 0 ? 1.0 : 0.0) : store.gastosMes / store.ingresosMes;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: caja(color: const Color(0xFFFFE066)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Te queda en $mes',
            style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black54),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: saldo.toDouble()),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => FittedBox(
              child: Text(
                plata(v.round()),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: saldo < 0 ? rojo : tinta,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          BarraProgreso(valor: uso, color: uso < 0.8 ? verde : (uso < 1 ? Colors.orange : rojo)),
          const SizedBox(height: 10),
          Row(
            children: [
              _Dato('Entró', store.ingresosMes, verde, '▲'),
              const SizedBox(width: 12),
              _Dato('Salió', store.gastosMes, rojo, '▼'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String label;
  final int monto;
  final Color color;
  final String flecha;
  const _Dato(this.label, this.monto, this.color, this.flecha);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tinta, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$flecha $label',
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13),
          ),
          FittedBox(
            child: Text(plata(monto), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          ),
        ],
      ),
    ),
  );
}

class _FilaMovimiento extends StatelessWidget {
  final Movimiento m;
  const _FilaMovimiento(this.m);

  @override
  Widget build(BuildContext context) {
    final ingreso = m.tipo == TipoMov.ingreso;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => _editar(context, m),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: caja(radio: 18, sombra: 3),
          child: Row(
            children: [
              Icono(m.categoria.icono, color: m.categoria.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.titulo, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text(
                      m.categoria.nombre,
                      style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Text(
                '${ingreso ? '+' : '−'}${plata(m.monto)}',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ingreso ? verde : tinta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _editar(BuildContext context, Movimiento m) {
  final store = StoreScope.of(context);
  final montoCtrl = TextEditingController(text: plata(m.monto));
  var tipo = m.tipo;
  var cat = m.categoriaId;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: crema,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final cats = categorias.where((c) => c.tipo == tipo).toList();
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '“${m.nota}”',
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: montoCtrl,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                decoration: const InputDecoration(labelText: 'Monto (puedes escribir "30 lucas")'),
              ),
              const SizedBox(height: 12),
              SegmentedButton<TipoMov>(
                segments: const [
                  ButtonSegment(value: TipoMov.gasto, label: Text('Gasto')),
                  ButtonSegment(value: TipoMov.ingreso, label: Text('Ingreso')),
                ],
                selected: {tipo},
                onSelectionChanged: (v) => set(() {
                  tipo = v.first;
                  cat = categorias.firstWhere((c) => c.tipo == tipo).id;
                }),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in cats)
                    ChoiceChip(
                      avatar: Icon(c.icono, size: 18),
                      label: Text(c.nombre),
                      selected: cat == c.id,
                      onSelected: (_) => set(() => cat = c.id),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  BotonChoro(
                    color: Colors.white,
                    onTap: () {
                      store.borrarMovimiento(m.id);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Borrar', style: TextStyle(color: rojo)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BotonChoro(
                      onTap: () {
                        final monto = extraerMonto(normalizar(montoCtrl.text)) ?? m.monto;
                        store.actualizarMovimiento(
                          m.copyWith(
                            monto: monto,
                            tipo: tipo,
                            categoriaId: cat,
                            titulo: cat == m.categoriaId ? m.titulo : categoriaPorId(cat).nombre,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Barra de abajo: escribir o hablar.
class _BarraEntrada extends StatefulWidget {
  const _BarraEntrada();

  @override
  State<_BarraEntrada> createState() => _BarraEntradaState();
}

class _BarraEntradaState extends State<_BarraEntrada> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  final _foco = FocusNode();
  final _voz = SpeechToText();
  bool _vozLista = false;
  bool _escuchando = false;
  String? _locale;
  late final AnimationController _pulso = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  static const _ejemplos = [
    'gasté 30 lucas en bencina',
    'me llegó el sueldo, 2 palos',
    '6 lucas en puchos',
    'ahorré 50 lucas para Japón',
  ];
  int _ejemplo = 0;
  Timer? _rotar;

  /// Último registro (para el botón Deshacer) y su texto.
  (ResultadoRegistro, String)? _ultimo;
  Timer? _deshacerTimer;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() {}));
    _rotar = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _ctrl.text.isEmpty) setState(() => _ejemplo = (_ejemplo + 1) % _ejemplos.length);
    });
  }

  @override
  void dispose() {
    _rotar?.cancel();
    _deshacerTimer?.cancel();
    _ctrl.dispose();
    _foco.dispose();
    _pulso.dispose();
    _voz.cancel();
    super.dispose();
  }

  void _enviar() {
    final store = StoreScope.of(context);
    final texto = _ctrl.text;
    if (texto.trim().isEmpty) return;
    final r = store.registrar(texto);
    if (r == null) return;
    _ctrl.clear();
    _foco.unfocus();
    final m = r.movimiento;
    final msg = m != null
        ? 'Anotado: ${m.tipo == TipoMov.ingreso ? '+' : '−'}${plata(m.monto)} · ${m.categoria.nombre}'
        : 'Abonado ${plata(r.montoAbono!)} a ${r.meta!.nombre}';
    _deshacerTimer?.cancel();
    setState(() => _ultimo = (r, msg));
    _deshacerTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _ultimo = null);
    });
  }

  Future<void> _microfono() async {
    final store = StoreScope.of(context);
    if (_escuchando) {
      await _voz.stop();
      return;
    }
    if (!_vozLista) {
      _vozLista = await _voz.initialize(
        onStatus: (s) {
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _escuchando = false);
            _pulso.stop();
          }
        },
        onError: (e) {
          if (!mounted) return;
          setState(() => _escuchando = false);
          _pulso.stop();
          if (e.errorMsg != 'error_no_match') {
            store.decir('No te escuché bien, compare. Inténtalo de nuevo o escríbelo.', Animo.sudando);
          }
        },
      );
      if (!_vozLista) {
        store.decir(
          'Sin permiso de micrófono no te puedo escuchar. Actívalo en Ajustes o escríbeme nomás.',
          Animo.sudando,
        );
        return;
      }
      final locales = await _voz.locales();
      String? buscar(String id) =>
          locales.where((l) => l.localeId.replaceAll('-', '_').toLowerCase() == id).firstOrNull?.localeId;
      _locale =
          buscar('es_cl') ??
          buscar('es_419') ??
          buscar('es_mx') ??
          buscar('es_es') ??
          locales.where((l) => l.localeId.toLowerCase().startsWith('es')).firstOrNull?.localeId;
    }
    _ctrl.clear();
    setState(() => _escuchando = true);
    _pulso.repeat(reverse: true);
    await _voz.listen(
      listenOptions: SpeechListenOptions(
        localeId: _locale,
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        listenMode: ListenMode.dictation,
      ),
      onResult: (SpeechRecognitionResult r) {
        _ctrl.text = r.recognizedWords;
        if (r.finalResult && r.recognizedWords.trim().isNotEmpty) _enviar();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hayTexto = _ctrl.text.trim().isNotEmpty;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        color: crema,
        border: Border(top: BorderSide(color: tinta, width: 2.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: _ultimo == null ? const SizedBox(width: double.infinity) : _tarjetaDeshacer(_ultimo!),
          ),
          _filaEntrada(hayTexto),
        ],
      ),
    );
  }

  Widget _tarjetaDeshacer((ResultadoRegistro, String) ultimo) {
    final (r, msg) = ultimo;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
        decoration: BoxDecoration(color: tinta, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: verde, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () {
                StoreScope.of(context).deshacer(r);
                _deshacerTimer?.cancel();
                setState(() => _ultimo = null);
              },
              child: const Text(
                'Deshacer',
                style: TextStyle(color: amarillo, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaEntrada(bool hayTexto) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: caja(radio: 18, sombra: 3),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
              controller: _ctrl,
              focusNode: _foco,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _enviar(),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: _escuchando ? 'Te escucho…' : _ejemplos[_ejemplo],
                hintStyle: const TextStyle(color: Colors.black38, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        AnimatedBuilder(
          animation: _pulso,
          builder: (_, child) => Transform.scale(scale: 1 + _pulso.value * 0.12, child: child),
          child: Semantics(
            button: true,
            label: hayTexto ? 'Anotar' : (_escuchando ? 'Dejar de escuchar' : 'Hablar'),
            child: BotonChoro(
              color: _escuchando ? rojo : (hayTexto ? amarillo : rosa),
              radio: 30,
              padding: const EdgeInsets.all(14),
              onTap: hayTexto && !_escuchando ? _enviar : _microfono,
              child: Icon(
                hayTexto && !_escuchando ? Icons.send_rounded : (_escuchando ? Icons.stop_rounded : Icons.mic_rounded),
                color: tinta,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
