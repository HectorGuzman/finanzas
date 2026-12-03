import 'package:flutter/material.dart';

import '../chancho.dart';
import '../models.dart';
import '../parser.dart';
import '../ui.dart';

class MetasPantalla extends StatelessWidget {
  const MetasPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            'Metas',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: tinta),
          ),
        ),
        const ChanchoConGlobo(size: 110, horizontal: true),
        const SizedBox(height: 8),
        for (final m in store.metas) _TarjetaMeta(m),
        if (store.metas.isEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(18),
            decoration: caja(color: const Color(0xFFFFE8F1)),
            child: const Text(
              '¿Pa\' qué estai ahorrando? Un viaje, un auto, un fondo pa\' emergencias… Crea tu primera meta.',
              style: TextStyle(fontWeight: FontWeight.w700, height: 1.4),
            ),
          ),
        const SizedBox(height: 16),
        BotonChoro(color: rosa, onTap: () => _nuevaMeta(context), child: const Text('+ Nueva meta')),
        const SizedBox(height: 14),
        const Text(
          'Tip: en Inicio dile al chancho “ahorré 50 lucas para Japón” y lo abona solo.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _TarjetaMeta extends StatelessWidget {
  final Meta meta;
  const _TarjetaMeta(this.meta);

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final porSemana = meta.porSemana;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GestureDetector(
        onLongPress: () => _confirmarBorrar(context, () => store.borrarMeta(meta.id)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: caja(color: meta.cumplida ? const Color(0xFFD7F5EE) : Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icono(iconoMeta(meta.icono), color: amarillo, size: 48),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meta.nombre, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text(
                          '${plata(meta.ahorrado)} de ${plata(meta.objetivo)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(meta.progreso * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              BarraProgreso(valor: meta.progreso, color: meta.cumplida ? verde : amarillo, alto: 20),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      meta.cumplida
                          ? '¡Cumplida!'
                          : porSemana != null
                          ? 'Te faltan ${plataCorta(porSemana)} por semana pa\' llegar a tiempo.'
                          : 'Te faltan ${plata(meta.objetivo - meta.ahorrado)}.',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BotonChoro(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    onTap: () => _abonar(context, meta),
                    child: const Text('+ Abonar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _confirmarBorrar(BuildContext context, VoidCallback borrar) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('¿Borrar esta meta?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(
          onPressed: () {
            borrar();
            Navigator.pop(ctx);
          },
          child: const Text('Borrar', style: TextStyle(color: rojo)),
        ),
      ],
    ),
  );
}

Future<T?> _hoja<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: crema,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
  builder: (ctx) =>
      Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + MediaQuery.of(ctx).viewInsets.bottom), child: builder(ctx)),
);

void _abonar(BuildContext context, Meta meta) {
  final store = StoreScope.of(context);
  final ctrl = TextEditingController();
  void listo(BuildContext ctx, int monto) {
    store.abonarMeta(meta.id, monto);
    Navigator.pop(ctx);
  }

  _hoja<void>(
    context,
    (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Abonar a ${meta.nombre}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final v in [10000, 50000, 100000, 500000])
              BotonChoro(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: () => listo(ctx, v),
                child: Text(plataCorta(v)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: ctrl,
          autofocus: false,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          decoration: const InputDecoration(labelText: 'Otro monto (ej: 75 lucas)'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: BotonChoro(
            onTap: () {
              final m = extraerMonto(normalizar(ctrl.text));
              if (m != null && m > 0) listo(ctx, m);
            },
            child: const Text('Abonar'),
          ),
        ),
      ],
    ),
  );
}

void _nuevaMeta(BuildContext context) {
  final store = StoreScope.of(context);
  final nombre = TextEditingController();
  final monto = TextEditingController();
  final claves = iconosMeta.keys.toList();
  var icono = claves.first;
  DateTime? fecha;
  _hoja<void>(
    context,
    (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nueva meta', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final e in claves)
                GestureDetector(
                  onTap: () => set(() => icono = e),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: e == icono ? amarillo : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tinta, width: e == icono ? 2.5 : 1),
                    ),
                    child: Icon(iconoMeta(e), color: tinta, size: 26),
                  ),
                ),
            ],
          ),
          TextField(
            controller: nombre,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: '¿Pa\' qué? (ej: Viaje a Japón)'),
          ),
          TextField(
            controller: monto,
            decoration: const InputDecoration(labelText: '¿Cuánto? (ej: 3 palos)'),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            icon: const Icon(Icons.event_rounded, color: tinta),
            label: Text(
              fecha == null ? 'Ponerle fecha (opcional)' : 'Para el ${fechaCorta(fecha!)} ${fecha!.year}',
              style: const TextStyle(color: tinta, fontWeight: FontWeight.w800),
            ),
            onPressed: () async {
              final f = await showDatePicker(
                context: ctx,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                initialDate: DateTime.now().add(const Duration(days: 180)),
              );
              if (f != null) set(() => fecha = f);
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: BotonChoro(
              color: rosa,
              onTap: () {
                final m = extraerMonto(normalizar(monto.text));
                if (nombre.text.trim().isEmpty || m == null || m <= 0) return;
                store.crearMeta(nombre.text.trim(), icono, m, fecha);
                Navigator.pop(ctx);
              },
              child: const Text('Crear meta'),
            ),
          ),
        ],
      ),
    ),
  );
}
