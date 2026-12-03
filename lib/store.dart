import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'frases.dart';
import 'models.dart';
import 'parser.dart';

class Reaccion {
  final String texto;
  final Animo? animo; // null = usar el ánimo del mes
  final DateTime en;
  Reaccion(this.texto, [this.animo]) : en = DateTime.now();
}

class ResultadoRegistro {
  final Movimiento? movimiento;
  final Meta? meta;
  final int? montoAbono;
  ResultadoRegistro({this.movimiento, this.meta, this.montoAbono});
}

/// Estado de la app. Todo vive en el teléfono (SharedPreferences) por ahora.
class ChanchitoStore extends ChangeNotifier {
  final frases = Frases();
  List<Movimiento> movimientos = [];
  List<Meta> metas = [];
  int picante = 2;
  late Reaccion reaccion = Reaccion(frases.saludo());

  SharedPreferences? _prefs;

  Future<void> cargar() async {
    _prefs = await SharedPreferences.getInstance();
    final m = _prefs!.getString('movimientos');
    final g = _prefs!.getString('metas');
    if (m != null) {
      movimientos = (jsonDecode(m) as List).map((e) => Movimiento.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (g != null) {
      metas = (jsonDecode(g) as List).map((e) => Meta.fromJson(e as Map<String, dynamic>)).toList();
    }
    picante = _prefs!.getInt('picante') ?? 2;
    notifyListeners();
  }

  Future<void> _guardar() async {
    await _prefs?.setString('movimientos', jsonEncode(movimientos.map((e) => e.toJson()).toList()));
    await _prefs?.setString('metas', jsonEncode(metas.map((e) => e.toJson()).toList()));
    await _prefs?.setInt('picante', picante);
  }

  // ---------- Cálculos del mes ----------

  List<Movimiento> get delMes {
    final ahora = DateTime.now();
    return movimientos.where((m) => m.fecha.year == ahora.year && m.fecha.month == ahora.month).toList();
  }

  int get ingresosMes => delMes.where((m) => m.tipo == TipoMov.ingreso).fold(0, (a, m) => a + m.monto);
  int get gastosMes => delMes.where((m) => m.tipo == TipoMov.gasto).fold(0, (a, m) => a + m.monto);
  int get saldoMes => ingresosMes - gastosMes;

  /// Gasto del mes por categoría, de mayor a menor.
  List<MapEntry<Categoria, int>> get gastoPorCategoria {
    final mapa = <String, int>{};
    for (final m in delMes.where((m) => m.tipo == TipoMov.gasto)) {
      mapa[m.categoriaId] = (mapa[m.categoriaId] ?? 0) + m.monto;
    }
    final l = mapa.entries.map((e) => MapEntry(categoriaPorId(e.key), e.value)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return l;
  }

  /// El ánimo "de fondo" del chancho según cómo va el mes.
  Animo get animoDelMes {
    if (delMes.isEmpty) return Animo.choro;
    if (ingresosMes == 0) return gastosMes > 0 ? Animo.sudando : Animo.choro;
    final r = gastosMes / ingresosMes;
    if (r < 0.5) return Animo.feliz;
    if (r < 0.8) return Animo.choro;
    if (r < 1) return Animo.sudando;
    return Animo.desmayado;
  }

  // ---------- Acciones ----------

  int _toques = 0;

  /// Al tocar el chancho: saludo o un consejo según en qué se te va la plata.
  void tocarChancho() {
    _toques++;
    if (_toques.isOdd || gastoPorCategoria.isEmpty) {
      reaccion = Reaccion(frases.saludo());
    } else {
      final vicio = gastoPorCategoria.where((e) => e.key.vicio).firstOrNull;
      reaccion = Reaccion('Consejo: ${consejoPara((vicio ?? gastoPorCategoria.first).key.id)}');
    }
    notifyListeners();
  }

  /// El chancho dice algo (errores del micrófono, etc.).
  void decir(String texto, [Animo? animo]) {
    reaccion = Reaccion(texto, animo);
    notifyListeners();
  }

  void setPicante(int v) {
    picante = v;
    reaccion = Reaccion(switch (v) {
      1 => 'Modo suave activado. Voy a ser un caballero… más o menos.',
      2 => 'Modo directo. Te voy a decir las cosas como son, compare.',
      _ => 'Modo sin filtro. Después no te quejí.',
    }, v == 3 ? Animo.enojado : Animo.feliz);
    _guardar();
    notifyListeners();
  }

  /// Registra una frase. Devuelve lo que se creó (para poder deshacer), o null si no se entendió.
  ResultadoRegistro? registrar(String texto) {
    if (texto.trim().isEmpty) return null;
    final i = interpretar(texto);
    if (i.monto == null || i.monto == 0) {
      reaccion = Reaccion(frases.sinMonto(), Animo.sudando);
      notifyListeners();
      return null;
    }

    if (i.esAbono) return _abonar(i.monto!, i.metaBuscada);

    final mov = Movimiento(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      monto: i.monto!,
      tipo: i.tipo,
      categoriaId: i.categoria.id,
      titulo: i.titulo,
      nota: texto.trim(),
      fecha: i.fecha,
    );
    movimientos.insert(0, mov);
    movimientos.sort((a, b) => b.fecha.compareTo(a.fecha));
    _reaccionarA(mov, sensible: i.sensible);
    _guardar();
    notifyListeners();
    return ResultadoRegistro(movimiento: mov);
  }

  void _reaccionarA(Movimiento mov, {bool sensible = false}) {
    if (sensible) {
      reaccion = Reaccion(frases.sensible(), Animo.choro);
      return;
    }
    final mismos = delMes.where((m) => m.categoriaId == mov.categoriaId);
    final texto = frases.reaccion(
      mov.categoria,
      picante,
      monto: mov.monto,
      total: mismos.fold(0, (a, m) => a + m.monto),
      veces: mismos.length,
    );
    Animo? animo;
    if (mov.tipo == TipoMov.ingreso) {
      animo = Animo.celebrando;
    } else if (mov.categoria.vicio && picante >= 2) {
      animo = Animo.enojado;
    } else if (ingresosMes > 0 && mov.monto > ingresosMes * 0.3) {
      animo = Animo.sudando;
    }
    reaccion = Reaccion(texto, animo);
  }

  ResultadoRegistro? _abonar(int monto, String? buscada) {
    if (metas.isEmpty) {
      reaccion = Reaccion(
        'Todavía no tenís metas, compare. Crea una en la pestaña Metas y ahí le echamos lucas.',
        Animo.sudando,
      );
      notifyListeners();
      return null;
    }
    Meta meta = metas.first;
    if (buscada != null) {
      final palabras = normalizar(buscada).split(' ').where((p) => p.length > 2);
      var mejor = 0;
      for (final m in metas) {
        final nombre = normalizar(m.nombre);
        final puntos = palabras.where(nombre.contains).length;
        if (puntos > mejor) {
          mejor = puntos;
          meta = m;
        }
      }
    }
    abonarMeta(meta.id, monto);
    return ResultadoRegistro(meta: meta, montoAbono: monto);
  }

  void abonarMeta(String id, int monto) {
    final idx = metas.indexWhere((m) => m.id == id);
    if (idx < 0) return;
    final antes = metas[idx];
    final ahora = antes.copyWith(ahorrado: (antes.ahorrado + monto).clamp(0, 1 << 62));
    metas[idx] = ahora;
    if (monto < 0) {
      reaccion = Reaccion(
        'Sacaste ${plata(-monto)} de "${ahora.nombre}". Ojalá haya sido por algo bueno…',
        Animo.sudando,
      );
    } else if (ahora.cumplida && !antes.cumplida) {
      reaccion = Reaccion('¡META CUMPLIDA! "${ahora.nombre}" lista. Date un gustito… chiquitito.', Animo.celebrando);
    } else {
      final pct = (ahora.progreso * 100).round();
      reaccion = Reaccion(
        '¡Eso, compare! ${plataCorta(monto)} más para "${ahora.nombre}". Vamos en $pct%.',
        Animo.celebrando,
      );
    }
    _guardar();
    notifyListeners();
  }

  void deshacer(ResultadoRegistro r) {
    if (r.movimiento != null) {
      movimientos.removeWhere((m) => m.id == r.movimiento!.id);
      reaccion = Reaccion('Ya, borrado. Como si nunca hubiera pasado.');
    } else if (r.meta != null && r.montoAbono != null) {
      final idx = metas.indexWhere((m) => m.id == r.meta!.id);
      if (idx >= 0) metas[idx] = metas[idx].copyWith(ahorrado: metas[idx].ahorrado - r.montoAbono!);
      reaccion = Reaccion('Ya, saqué ese abono.');
    }
    _guardar();
    notifyListeners();
  }

  void actualizarMovimiento(Movimiento m) {
    final idx = movimientos.indexWhere((x) => x.id == m.id);
    if (idx < 0) return;
    movimientos[idx] = m;
    reaccion = Reaccion('Corregido. Nadie es perfecto, ni yo.');
    _guardar();
    notifyListeners();
  }

  void borrarMovimiento(String id) {
    movimientos.removeWhere((m) => m.id == id);
    reaccion = Reaccion('Borrado. ¿Seguimos?');
    _guardar();
    notifyListeners();
  }

  void crearMeta(String nombre, String icono, int objetivo, DateTime? fecha) {
    metas.add(
      Meta(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        nombre: nombre,
        icono: icono,
        objetivo: objetivo,
        fechaLimite: fecha,
      ),
    );
    reaccion = Reaccion('Meta nueva: "$nombre" por ${plataCorta(objetivo)}. Yo te voy a estar vigilando.', Animo.feliz);
    _guardar();
    notifyListeners();
  }

  void borrarMeta(String id) {
    metas.removeWhere((m) => m.id == id);
    _guardar();
    notifyListeners();
  }

  // ---------- Datos de ejemplo / reset ----------

  void cargarEjemplo() {
    final hoy = DateTime.now();
    DateTime d(int dias) => hoy.subtract(Duration(days: dias));
    final ejemplos = [
      ('me llegó el sueldo, 2 palos 800', 0),
      ('gasté 45 lucas en bencina', 1),
      ('compré cigarros 6 lucas', 1),
      ('pedí sushi por rappi 18 lucas', 2),
      ('pagué el arriendo 550 lucas', 2),
      ('fui al lider 85 lucas', 3),
      ('6 lucas en puchos', 4),
      ('chelas con los cabros 22 lucas', 5),
      ('cafecito 3500', 5),
      ('uber 7 lucas', 6),
      ('netflix 9 lucas', 7),
    ];
    for (final (txt, dias) in ejemplos) {
      final i = interpretar(txt, ahora: d(dias));
      if (i.monto == null) continue;
      movimientos.add(
        Movimiento(
          id: '${d(dias).microsecondsSinceEpoch}${txt.hashCode}',
          monto: i.monto!,
          tipo: i.tipo,
          categoriaId: i.categoria.id,
          titulo: i.titulo,
          nota: txt,
          fecha: i.fecha,
        ),
      );
    }
    movimientos.sort((a, b) => b.fecha.compareTo(a.fecha));
    if (metas.isEmpty) {
      metas.addAll([
        Meta(
          id: 'm1',
          nombre: 'Viaje a Japón',
          icono: 'avion',
          objetivo: 3000000,
          ahorrado: 650000,
          fechaLimite: DateTime(hoy.year + 1, 7, 1),
        ),
        Meta(id: 'm2', nombre: 'Fondo de emergencia', icono: 'salvavidas', objetivo: 1500000, ahorrado: 900000),
      ]);
    }
    reaccion = Reaccion('Cargué datos de ejemplo. Mira lo que fumaste, compare…', Animo.enojado);
    _guardar();
    notifyListeners();
  }

  void borrarTodo() {
    movimientos.clear();
    metas.clear();
    reaccion = Reaccion('Borrón y cuenta nueva. Partimos de cero, compare.');
    _guardar();
    notifyListeners();
  }
}
