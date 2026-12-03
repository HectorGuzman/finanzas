import 'models.dart';

/// Resultado de entender una frase como "gasté 30 lucas en bencina".
class Interpretacion {
  final int? monto;
  final TipoMov tipo;
  final Categoria categoria;
  final String titulo;
  final DateTime fecha;

  /// Gasto que no da para chiste (funeral, hospital, etc.).
  final bool sensible;

  /// "ahorré 50 lucas para japón" → abono a una meta.
  final bool esAbono;
  final String? metaBuscada;

  const Interpretacion({
    required this.monto,
    required this.tipo,
    required this.categoria,
    required this.titulo,
    required this.fecha,
    this.sensible = false,
    this.esAbono = false,
    this.metaBuscada,
  });
}

String normalizar(String s) {
  const de = 'áéíóúüàèìòùñ';
  const a = 'aeiouuaeioun';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = de.indexOf(ch);
    b.write(i >= 0 ? a[i] : ch);
  }
  return b.toString();
}

const _numPalabras = <String, int>{
  'un': 1,
  'uno': 1,
  'una': 1,
  'dos': 2,
  'tres': 3,
  'cuatro': 4,
  'cinco': 5,
  'seis': 6,
  'siete': 7,
  'ocho': 8,
  'nueve': 9,
  'diez': 10,
  'once': 11,
  'doce': 12,
  'trece': 13,
  'catorce': 14,
  'quince': 15,
  'veinte': 20,
  'veinticinco': 25,
  'treinta': 30,
  'cuarenta': 40,
  'cincuenta': 50,
  'sesenta': 60,
  'setenta': 70,
  'ochenta': 80,
  'noventa': 90,
  'cien': 100,
  'ciento': 100,
  'doscientos': 200,
  'doscientas': 200,
  'trescientos': 300,
  'trescientas': 300,
  'cuatrocientos': 400,
  'quinientos': 500,
  'quinientas': 500,
  'seiscientos': 600,
  'setecientos': 700,
  'ochocientos': 800,
  'novecientos': 900,
};

const _unidades = <String, int>{
  'luca': 1000,
  'lucas': 1000,
  'k': 1000,
  'mil': 1000,
  'palo': 1000000,
  'palos': 1000000,
  'millon': 1000000,
  'millones': 1000000,
  'm': 1000000,
  'mm': 1000000,
  'gamba': 100,
  'gambas': 100,
  'quina': 500,
  'quinas': 500,
};

/// "30.000" → 30000 · "30,000" → 30000 · "4,2" → 4.2 · "4.5" → 4.5
double? _numeroDeToken(String t) {
  if (RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(t)) return double.parse(t.replaceAll(RegExp(r'[.,]'), ''));
  if (RegExp(r'^\d+[.,]\d{1,2}$').hasMatch(t)) return double.parse(t.replaceAll(',', '.'));
  if (RegExp(r'^\d+$').hasMatch(t)) return double.parse(t);
  return null;
}

class _Monto {
  final int inicio;
  final int fin; // índice siguiente al último token usado
  final double valor;
  final bool conUnidad;
  final int mult;
  _Monto(this.inicio, this.fin, this.valor, this.conUnidad, this.mult);
}

/// Encuentra el monto en una frase chilena: lucas, palos, gambas, "4 palos 200", "medio palo", etc.
int? extraerMonto(String textoNormalizado) {
  var t = textoNormalizado
      .replaceAll(r'$', ' ')
      .replaceAllMapped(RegExp(r'(\d)([a-z])'), (m) => '${m[1]} ${m[2]}')
      .replaceAll(RegExp(r'[!?¿¡;:"]'), ' ');
  final tk = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).map((s) => s.replaceAll(RegExp(r'[.,]$'), '')).toList();

  final montos = <_Monto>[];
  var i = 0;
  while (i < tk.length) {
    double? n;
    var j = i;
    var esPalabra = false;
    final num = _numeroDeToken(tk[i]);
    if (num != null) {
      n = num;
      j = i + 1;
    } else if (_numPalabras.containsKey(tk[i])) {
      n = _numPalabras[tk[i]]!.toDouble();
      j = i + 1;
      esPalabra = true;
      // "treinta y cinco", "ciento veinte"
      while (j < tk.length) {
        if (tk[j] == 'y' && j + 1 < tk.length && (_numPalabras[tk[j + 1]] ?? 99) < 10) {
          n = n! + _numPalabras[tk[j + 1]]!;
          j += 2;
        } else if (_numPalabras.containsKey(tk[j]) && _numPalabras[tk[j]]! < n!) {
          n = n + _numPalabras[tk[j]]!;
          j += 1;
        } else {
          break;
        }
      }
    } else if ((tk[i] == 'medio' || tk[i] == 'media') && i + 1 < tk.length && _unidades.containsKey(tk[i + 1])) {
      n = 0.5;
      j = i + 1;
      esPalabra = true;
    } else if (tk[i] == 'mil' || tk[i] == 'luca' || tk[i] == 'palo' || tk[i] == 'gamba' || tk[i] == 'quina') {
      // "mil pesos", "luca y media": la unidad sola vale 1
      n = 1;
      j = i;
      esPalabra = true;
    }
    if (n == null) {
      i++;
      continue;
    }
    var mult = 1;
    var conUnidad = false;
    if (j < tk.length && _unidades.containsKey(tk[j])) {
      mult = _unidades[tk[j]]!;
      conUnidad = true;
      j++;
      // "palo y medio", "luca y media"
      if (j + 1 < tk.length && tk[j] == 'y' && (tk[j + 1] == 'medio' || tk[j + 1] == 'media')) {
        n = n + 0.5;
        j += 2;
      }
    }
    if (esPalabra && !conUnidad) {
      // "una polera" no es un monto
      i = j;
      continue;
    }
    montos.add(_Monto(i, j, n * mult, conUnidad, mult));
    i = j;
  }
  if (montos.isEmpty) return null;

  // Juntar "4 palos 200" / "4 millones 200 mil" / "4 palos 200 lucas"
  final grupos = <_Monto>[];
  for (final m in montos) {
    if (grupos.isNotEmpty) {
      final prev = grupos.last;
      if (prev.mult == 1000000 && m.inicio == prev.fin && m.mult < 1000000) {
        final extra = (!m.conUnidad && m.valor < 1000) ? m.valor * 1000 : m.valor;
        grupos[grupos.length - 1] = _Monto(prev.inicio, m.fin, prev.valor + extra, true, prev.mult);
        continue;
      }
    }
    grupos.add(m);
  }

  final conUnidad = grupos.where((g) => g.conUnidad).toList();
  if (conUnidad.isNotEmpty) return conUnidad.first.valor.round();
  final mayor = grupos.reduce((a, b) => a.valor >= b.valor ? a : b);
  return mayor.valor.round();
}

const _verbosIngreso = [
  'me pagaron',
  'me llego',
  'me llegaron',
  'me depositaron',
  'me transfirieron',
  'recibi',
  'gane',
  'cobre',
  'me devolvieron',
  'me cayo',
  'me cayeron',
];
const _verbosGasto = [
  'gaste',
  'pague',
  'compre',
  'me gaste',
  'salio',
  'costo',
  'perdi',
  'aposte',
  'cargue',
  'pedi',
  'tome',
  'fume',
];
const _verbosAbono = ['ahorre', 'guarde', 'abone', 'eche al chancho', 'meti al chancho', 'aparte'];
const _sensibles = [
  'funeral',
  'velorio',
  'cementerio',
  'sepultura',
  'hospital',
  'clinica',
  'urgencia',
  'quimio',
  'oncolog',
  'cancer',
  'dialisis',
  'operacion',
  'cirugia',
  'psiquiatr',
  'licencia medica',
  'accidente',
];

bool _contiene(String texto, String frase) =>
    RegExp('(^|[^a-z0-9])${RegExp.escape(frase)}(\$|[^a-z0-9])').hasMatch(texto);

String _capitalizar(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

Interpretacion interpretar(String original, {DateTime? ahora}) {
  final hoy = ahora ?? DateTime.now();
  final t = normalizar(original.trim());
  final monto = extraerMonto(t);

  var fecha = hoy;
  if (_contiene(t, 'anteayer') || t.contains('antes de ayer')) {
    fecha = hoy.subtract(const Duration(days: 2));
  } else if (_contiene(t, 'ayer')) {
    fecha = hoy.subtract(const Duration(days: 1));
  }

  // ¿Abono a meta?
  if (_verbosAbono.any((v) => _contiene(t, v))) {
    final m = RegExp(r'\bpara (?:el |la |mi |los |las )?(.+)$').firstMatch(t);
    return Interpretacion(
      monto: monto,
      tipo: TipoMov.gasto,
      categoria: categoriaPorId('otros'),
      titulo: 'Ahorro',
      fecha: fecha,
      esAbono: true,
      metaBuscada: m?.group(1)?.trim(),
    );
  }

  // Categoría por palabras clave (la frase más larga gana: "uber eats" antes que "uber")
  Categoria? cat;
  String? clave;
  for (final c in categorias) {
    for (final k in c.claves) {
      if (_contiene(t, k) && (clave == null || k.length > clave.length)) {
        cat = c;
        clave = k;
      }
    }
  }

  TipoMov tipo;
  if (_verbosIngreso.any((v) => _contiene(t, v))) {
    tipo = TipoMov.ingreso;
  } else if (_verbosGasto.any((v) => _contiene(t, v))) {
    tipo = TipoMov.gasto;
  } else if (cat?.tipo == TipoMov.ingreso) {
    tipo = TipoMov.ingreso;
  } else {
    tipo = TipoMov.gasto;
  }

  // Coherencia tipo ↔ categoría
  if (tipo == TipoMov.ingreso && (cat == null || cat.tipo != TipoMov.ingreso)) {
    cat = categoriaPorId(t.contains('sueldo') ? 'sueldo' : 'extra');
  }
  if (tipo == TipoMov.gasto && (cat == null || cat.tipo == TipoMov.ingreso)) {
    // "pagué el sueldo de la nana" → gasto de casa
    cat = cat?.id == 'sueldo' ? categoriaPorId('cuentas') : categoriaPorId('otros');
    if (clave == null || cat.id == 'otros') clave = null;
  }

  final sensible = _sensibles.any((s) => t.contains(s));
  final categoria = cat ?? categoriaPorId('otros');

  String titulo;
  if (clave != null && categoria.id != 'otros') {
    titulo = _capitalizar(clave);
  } else {
    // Sin categoría clara: usamos lo que viene después de "en"/"de"
    final m = RegExp(r'\b(?:en|de|por|para) (?:el |la |los |las |un |una |unos |unas )?([a-z ]{3,40})$').firstMatch(t);
    titulo = m != null ? _capitalizar(m.group(1)!.trim()) : (tipo == TipoMov.ingreso ? 'Ingreso' : 'Gasto');
  }

  return Interpretacion(
    monto: monto,
    tipo: tipo,
    categoria: categoria,
    titulo: titulo,
    fecha: fecha,
    sensible: sensible,
  );
}
